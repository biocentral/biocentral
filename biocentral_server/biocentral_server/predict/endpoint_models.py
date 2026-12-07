from typing import Dict, List
from pydantic import BaseModel, Field, field_validator, ValidationInfo

from ..server_management.request_validation import validate_protein_sequences
from .models import BiocentralPredictionModel, ModelMetadata


class ModelMetadataResponse(BaseModel):
    metadata: List[ModelMetadata] = Field(
        description="List of model metadata", min_length=1
    )


class PredictionRequest(BaseModel):
    model_names: List[BiocentralPredictionModel] = Field(
        min_length=1,
        description="List of model names to use for prediction",
        examples=[
            BiocentralPredictionModel.BindEmbed,
            BiocentralPredictionModel.ProtT5SecondaryStructure,
        ],
    )
    sequence_input: Dict[str, str] = Field(
        min_length=1,
        description="Dictionary mapping sequence IDs to protein sequences"
    )

    @field_validator("sequence_input")
    def validate_sequences(cls, v, info: ValidationInfo):
        return validate_protein_sequences(v)
