from enum import Enum
from pydantic import BaseModel, Field
from typing import Optional, List, Tuple


class OutputType(Enum):
    PER_RESIDUE = "per_residue"
    PER_SEQUENCE = "per_sequence"
    MUTATION = "mutation"


class OutputClass(BaseModel):
    shortcut: str = Field(description="Shortcut of the label")
    label: str = Field(description="Label of the class")
    description: str = Field(description="Description of the class")


class ModelOutputMetaData(BaseModel):
    name: str = Field(description="Name of the output")
    description: str = Field(description="Description of the output")
    output_type: OutputType = Field(description="Type of output")
    value_type: str = Field(description="Type of output values")
    classes: Optional[List[OutputClass]] = Field(
        default=None,
        description="List of output classes for categorical outputs",
    ) # for discrete outputs
    value_range: Optional[Tuple[float, float]] = Field(
        default=None, description="Value range of predictions for continuous outputs"
    )  # for continuous outputs
    unit: Optional[str] = Field(
        default=None, description="Optional unit for numerical outputs"
    )
    higher_is: Optional[str] = Field(
        default=None,
        description="Interpretation of higher values for continuous outputs (e.g. 'ordered' or 'disordered')",
    )
    threshold: Optional[float] = Field(
        default=None,
        description="Optional threshold separating two interpretations of a continuous output",
    )
