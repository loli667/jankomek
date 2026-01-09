from datetime import datetime

from pydantic import BaseModel


class SelfCheckinBase(BaseModel):
    emotion: str
    body_state: str | None = None
    thought: str | None = None


class SelfCheckinCreate(SelfCheckinBase):
    pass


class SelfCheckinResponse(SelfCheckinBase):
    id: int
    created_at: datetime

    class Config:
        from_attributes = True
