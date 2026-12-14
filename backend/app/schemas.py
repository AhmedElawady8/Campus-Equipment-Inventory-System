from pydantic import BaseModel, Field, model_validator


class TransferRequest(BaseModel):
    equipment_id: int = Field(gt=0)
    source_store_id: int = Field(gt=0)
    destination_store_id: int = Field(gt=0)
    quantity: int = Field(gt=0)

    @model_validator(mode="after")
    def stores_must_be_different(self):
        if self.source_store_id == self.destination_store_id:
            raise ValueError("Source and destination stores must be different.")
        return self


class AddCartonsRequest(BaseModel):
    store_id: int = Field(gt=0)
    equipment_id: int = Field(gt=0)
    carton_count: int = Field(ge=1, le=5)
