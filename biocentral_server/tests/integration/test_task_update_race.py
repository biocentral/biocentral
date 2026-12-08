"""Polling a task delivers every update it reported before the one saying it finished.

Runs against a real Redis and a real rq worker. Needs REDIS_JOBS_HOST and REDIS_JOBS_PORT,
e.g. from .env.ci with the redis-jobs service of docker-compose.ci.yml running, and no other
worker on that Redis. Skipped otherwise.

A poll reads the job hash and unpickles it, including job.meta, and then reads the status. The
bigger job.meta is, the longer this takes, and the more likely the job finishes in between
and the poll reports FINISHED with a stale job.meta. A task that reports a lot of data before
its last updates opens this window wide enough to hit it on every run.
"""

import multiprocessing
import os
import time

import pytest
from biotrainer_core.data_classes import SequenceData
from redis import Redis
from rq import SimpleWorker

from biocentral_server.server_management import (
    TaskDTO,
    TaskInterface,
    TaskManager,
    TaskStatus,
)

REDIS_HOST = os.getenv("REDIS_JOBS_HOST")
REDIS_PORT = int(os.getenv("REDIS_JOBS_PORT", 6379))

pytestmark = [
    pytest.mark.integration,
    pytest.mark.skipif(
        not REDIS_HOST, reason="needs a Redis via REDIS_JOBS_HOST and REDIS_JOBS_PORT"
    ),
]

N_BULK = 10_000
LAST_UPDATES = ["u0", "u1", "u2"]


class BulkyTask(TaskInterface):
    """Reports a bulky update to inflate job.meta, then a few small ones."""

    def run_task(self, update_dto_callback):
        bulk = [SequenceData(seq_id=f"s{i}", seq="ACDEFGHIK") for i in range(N_BULK)]
        update_dto_callback(
            TaskDTO(status=TaskStatus.RUNNING, error="bulk", embeddings=bulk)
        )
        for update in LAST_UPDATES:
            update_dto_callback(TaskDTO(status=TaskStatus.RUNNING, error=update))
        return TaskDTO(status=TaskStatus.FINISHED, error="finished")


def _work_queue():
    SimpleWorker(["default"], connection=Redis(REDIS_HOST, REDIS_PORT)).work(burst=True)


def test_task_finishing_during_poll_loses_no_updates():
    task_manager = TaskManager()
    task_id = task_manager.add_task(BulkyTask())
    worker = multiprocessing.get_context("fork").Process(target=_work_queue)
    worker.start()

    delivered = []
    deadline = time.monotonic() + 120
    try:
        while not delivered or delivered[-1].error != "finished":
            assert time.monotonic() < deadline, "task did not finish"
            delivered += task_manager.get_new_task_updates(task_id)
    finally:
        worker.join()
        task_manager.redis_conn.delete(
            f"rq:job:{task_id}", task_manager._get_redis_task_counter_key(task_id)
        )

    # Clients stop polling once they receive FINISHED
    assert [dto.error for dto in delivered] == ["bulk", *LAST_UPDATES, "finished"]
