from datetime import date, datetime

from pydantic import BaseModel, Field


class MoodEntryBase(BaseModel):
    mood_score: int = Field(ge=1, le=5)
    note: str | None = None


class MoodEntryCreate(MoodEntryBase):
    pass


class MoodEntryResponse(MoodEntryBase):
    id: int
    sentiment: str
    entry_date: date
    created_at: datetime

    class Config:
        from_attributes = True
