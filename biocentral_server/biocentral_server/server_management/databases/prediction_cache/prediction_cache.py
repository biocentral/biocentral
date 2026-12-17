from __future__ import annotations

import os
import json
import hashlib
import psycopg

from contextlib import contextmanager
from pydantic import TypeAdapter
from psycopg.types.json import Jsonb
from typing import Any, Dict, Iterable, List, Optional

from ...shared_endpoint_models.prediction_output import PredictionOutput

from ....utils import get_logger

logger = get_logger(__name__)

DATABASE_SUBTYPE_KEY_PREDICTION = "prediction"
DATABASE_SUBTYPE_KEY_PERPLEXITY = "perplexity"

_OUTPUT_ADAPTER = TypeAdapter(PredictionOutput)


class PredictionCache:
    """
    Persistent cache for per-sequence model results (predictions and perplexity).

    Results are stored in their own table `prediction_cache` (the embeddings table is untouched).
    Only the *raw values* are stored (JSONB), keyed by (sequence hash, model key, kind).
    Neither the sequence nor any dataset / user information is stored.

    Prediction outputs are stored as a list of {"kind", "name", "values"}. The (static) output metadata
    is not stored, it is re-attached from the current model metadata when reading.
    All cache errors are non-fatal: a failing cache behaves like a cache miss.
    """

    _instance: Optional[PredictionCache] = None

    def __init__(self, postgres_config: Optional[Dict[str, Any]] = None):
        self.db_config = postgres_config or {
            "host": os.getenv("POSTGRES_HOST"),
            "port": os.getenv("POSTGRES_PORT"),
            "dbname": os.getenv("POSTGRES_DB"),
            "user": os.getenv("POSTGRES_USER"),
            "password": os.getenv("POSTGRES_PASSWORD"),
        }
        self._init_db()

    @classmethod
    def get_instance(cls) -> PredictionCache:
        if cls._instance is None:
            cls._instance = cls()
        assert cls._instance is not None, f"PredictionCache instance is None in singleton creation"
        return cls._instance

    @contextmanager
    def _get_connection(self):
        conn = psycopg.connect(**self.db_config)
        try:
            yield conn
        finally:
            conn.close()

    def _init_db(self):
        with self._get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                            CREATE TABLE IF NOT EXISTS prediction_cache
                            (
                                sequence_hash TEXT,
                                model_key     TEXT,
                                kind          TEXT,
                                result        JSONB,
                                created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                last_accessed TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                PRIMARY KEY (sequence_hash, model_key, kind)
                            )
                            """)
                cur.execute("""
                            CREATE INDEX IF NOT EXISTS idx_prediction_cache_last_accessed
                                ON prediction_cache (last_accessed)
                            """)
            conn.commit()

    # ** Keys **
    @staticmethod
    def model_key(name: str, *identity_parts: Any) -> str:
        """Model identity: name + fingerprint of everything that changes results (version, metadata, ...)."""
        fingerprint = hashlib.md5(
            json.dumps([str(p) for p in identity_parts], sort_keys=True).encode("utf8")
        ).hexdigest()[:12]
        return f"{name}:{fingerprint}"

    # ** Generic storage **
    def _get_raw(self, hashes: Iterable[str], model_key: str, kind: str) -> Dict[str, Any]:
        hashes = list(set(hashes))
        if not hashes:
            return {}
        try:
            with self._get_connection() as conn:
                with conn.cursor() as cur:
                    cur.execute(
                        """
                        SELECT sequence_hash, result
                        FROM prediction_cache
                        WHERE sequence_hash = ANY (%s) AND model_key = %s AND kind = %s
                        """,
                        [hashes, model_key, kind],
                    )
                    rows = cur.fetchall()
                    if rows:
                        # Skip locked rows, access tracking must never block or deadlock
                        cur.execute(
                            """
                            UPDATE prediction_cache
                            SET last_accessed = CURRENT_TIMESTAMP
                            WHERE (sequence_hash, model_key, kind) IN (SELECT sequence_hash, model_key, kind
                                                                       FROM prediction_cache
                                                                       WHERE sequence_hash = ANY (%s)
                                                                         AND model_key = %s
                                                                         AND kind = %s
                                                                           FOR UPDATE SKIP LOCKED)
                            """,
                            [[r[0] for r in rows], model_key, kind],
                        )
                conn.commit()
            return {row[0]: row[1] for row in rows}
        except Exception as e:
            logger.error(f"Error reading prediction cache: {e}")
            return {}

    def _set_raw(self, items: Dict[str, Any], model_key: str, kind: str) -> None:
        if not items:
            return
        # Primary key order avoids deadlocks between concurrent writers
        rows = [(h, model_key, kind, Jsonb(items[h])) for h in sorted(items)]
        try:
            with self._get_connection() as conn:
                with conn.cursor() as cur:
                    cur.executemany(
                        """
                        INSERT INTO prediction_cache (sequence_hash, model_key, kind, result)
                        VALUES (%s, %s, %s, %s)
                        ON CONFLICT (sequence_hash, model_key, kind) DO UPDATE SET result        = EXCLUDED.result,
                                                                                   last_accessed = CURRENT_TIMESTAMP
                        """,
                        rows,
                    )
                conn.commit()
        except Exception as e:
            logger.error(f"Error writing prediction cache: {e}")

    # ** Predictions **
    def get_predictions(
        self, hashes: Iterable[str], model_key: str, output_metadata: Dict[str, Any]
    ) -> Dict[str, List[PredictionOutput]]:
        """
        :param output_metadata: Mapping output name -> ModelOutputMetaData of the *current* model
        :return: Mapping sequence hash -> typed outputs, for cache hits only
        """
        results: Dict[str, List[PredictionOutput]] = {}
        for seq_hash, raw_outputs in self._get_raw(hashes, model_key, DATABASE_SUBTYPE_KEY_PREDICTION).items():
            try:
                results[seq_hash] = [
                    _OUTPUT_ADAPTER.validate_python(
                        {
                            "kind": raw["kind"],
                            "output": output_metadata[raw["name"]],
                            "values": raw["values"],
                        }
                    )
                    for raw in raw_outputs
                ]
            except Exception as e:
                # Stale / incompatible entry: treat as miss, will be overwritten
                logger.warning(f"Ignoring unreadable cached prediction: {e}")
        return results

    def set_predictions(self, predictions: Dict[str, List[PredictionOutput]], model_key: str) -> None:
        """Store only the raw values of each output, not its metadata."""
        self._set_raw(
            {
                seq_hash: [
                    {
                        "kind": out.kind.value,
                        "name": out.output.name,
                        "values": out.model_dump(mode="json")["values"],
                    }
                    for out in outputs
                ]
                for seq_hash, outputs in predictions.items()
            },
            model_key,
            DATABASE_SUBTYPE_KEY_PREDICTION,
        )

    # ** Perplexity **
    def get_perplexities(self, hashes: Iterable[str], plm_name: str) -> Dict[str, Dict[str, Any]]:
        """:return: Mapping sequence hash -> {"method": str, "value": float}"""
        return self._get_raw(hashes, self.model_key(plm_name), DATABASE_SUBTYPE_KEY_PERPLEXITY)

    def set_perplexities(self, values: Dict[str, float], plm_name: str, method: str) -> None:
        self._set_raw(
            {h: {"method": method, "value": float(v)} for h, v in values.items()},
            self.model_key(plm_name),
            DATABASE_SUBTYPE_KEY_PERPLEXITY,
        )

    # ** Maintenance **
    def cleanup(self, older_than_days: int = 90) -> int:
        """Delete entries not accessed for the given number of days."""
        try:
            with self._get_connection() as conn:
                with conn.cursor() as cur:
                    cur.execute(
                        """
                        DELETE FROM prediction_cache
                        WHERE last_accessed < CURRENT_TIMESTAMP - make_interval(days => %s)
                        """,
                        [older_than_days],
                    )
                    deleted = cur.rowcount
                conn.commit()
            return deleted
        except Exception as e:
            logger.error(f"Error cleaning prediction cache: {e}")
            return 0
