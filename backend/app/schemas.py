from pydantic import BaseModel, Field
from typing import Optional

class ProfitRequest(BaseModel):
    quantity_quintals: float = Field(gt=0, le=100000)
    expected_price_per_quintal: float = Field(ge=0)
    transport_cost: float = Field(default=0, ge=0)
    labour_cost: float = Field(default=0, ge=0)
    other_cost: float = Field(default=0, ge=0)

class ProfitResponse(BaseModel):
    gross_revenue: float
    total_cost: float
    estimated_net_amount: float
    note: str
