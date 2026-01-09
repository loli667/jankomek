from pydantic import BaseModel


class TherapyBase(BaseModel):
    category: str
    title: str
    description: str
    duration_minutes: int
    steps: str


class TherapyResponse(TherapyBase):
    id: int

    class Config:
        from_attributes = True


class TherapyProgressUpdate(BaseModel):
    therapy_id: int
    last_completed_step: int
    status: str
