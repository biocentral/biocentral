from typing import List, Dict
from ..server_management.request_validation import validate_protein_sequences
from .protein_analysis_task import DEFAULT_PERPLEXITY_PLM
from pydantic import BaseModel, Field
from pydantic import field_validator

from ..server_management import validate_embedder_name


class TaxonomyItem(BaseModel):
    taxonomy_id: int
    name: str
    family: str


class TaxonomyRequest(BaseModel):
    taxonomy_ids: List[int] = Field(
        min_length=1, description="List of taxonomy ids", examples=[9606, 1, 11292]
    )


class TaxonomyResponse(BaseModel):
    taxonomy: List[TaxonomyItem] = Field(description="List of taxonomy lookup results")


class ClusteringRequest(BaseModel):
    sequence_data: Dict[str, str] = Field(
        ...,
        description="Dictionary mapping sequence IDs to their amino acid sequence strings",
    )
    sequence_identity_threshold: float = Field(
        default=0.3,
        ge=0.0,
        le=1.0,
        description="Sequence identity threshold for clustering (between 0.0 and 1.0)",
    )


class ProteinAnalysisRequest(BaseModel):
    sequence_data: Dict[str, str] = Field(
        ...,
        min_length=1,
        description="Dictionary mapping sequence IDs to their amino acid sequence strings",
    )
    plm_name: str = Field(
        default=DEFAULT_PERPLEXITY_PLM,
        description="Name of the PLM to use for the perplexity calculation (default: ESM-2 650M)",
    )

    @field_validator("sequence_data")
    @classmethod
    def check_sequences(cls, value: Dict[str, str]) -> Dict[str, str]:
        return validate_protein_sequences(value)

    @field_validator("plm_name")
    @classmethod
    def check_embedder_name(cls, value: str) -> str:
        error = validate_embedder_name(value)
        if error is not None:
            raise ValueError(error)
        return value


class PerplexityRequest(BaseModel):
    sequence_data: Dict[str, str] = Field(
        ...,
        description="Dictionary mapping sequence IDs to their amino acid sequence strings",
    )
    plm_name: str = Field(..., description="Name of the PLM to use for perplexity calculation")

    @field_validator("plm_name")
    @classmethod
    def check_embedder_name(cls, value: str) -> str:
        error = validate_embedder_name(value)
        if error is not None:
            raise ValueError(error)
        return value
