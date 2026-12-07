from pydantic import BaseModel, Field
from typing import Optional, List
from biotrainer_core.data_classes import Protocol

from ..biocentral_prediction_model import BiocentralPredictionModel
from ....server_management.shared_endpoint_models.model_output import (
    OutputType,
    OutputClass,
    ModelOutputMetaData,
)

__all__ = ["OutputType", "OutputClass", "ModelOutputMetaData", "ModelMetadata"]


class ModelMetadata(BaseModel):
    name: BiocentralPredictionModel = Field(description="Model name")
    protocol: Protocol = Field(
        description="Protocol of model predictions", examples=Protocol.all()
    )
    description: str = Field(description="Model description")
    authors: str = Field(description="Authors of the model")
    model_link: str = Field(description="Link to the model's repository")
    citation: str = Field(description="Citation of the model")
    licence: str = Field(description="Licence of the model")
    outputs: List[ModelOutputMetaData] = Field(
        description="List of descriptions of model outputs"
    )
    model_size: str = Field(description="Size of the model in MB")
    embedder: str = Field(description="Name of the embedder used for the model")
    training_data_link: Optional[str] = Field(
        default=None,
        description="Link to the training data used for training the model",
    )
