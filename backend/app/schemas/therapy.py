from datetime import datetime
from typing import Literal

from pydantic import BaseModel, Field, field_validator


class TherapyBase(BaseModel):
    category: str
    title: str
    description: str
    duration_minutes: int
    steps: str
    recommended_reason: str | None = None


class TherapyResponse(TherapyBase):
    id: int

    class Config:
        from_attributes = True


class TherapyProgressUpdate(BaseModel):
    therapy_id: int
    last_completed_step: int = Field(ge=0)
    status: Literal["not_started", "in_progress", "completed"]
    reflection_note: str | None = None
    timer_remaining_seconds: int | None = Field(default=None, ge=0)
    timer_started_at: datetime | None = None
    timer_is_running: bool = False

    @field_validator("reflection_note", mode="before")
    @classmethod
    def normalize_reflection_note(cls, value: str | None) -> str | None:
        if value is None:
            return None
        normalized = value.strip()
        if not normalized:
            return None
        return normalized[:2000]


class TherapyProgressResponse(BaseModel):
    therapy_id: int
    status: str
    last_completed_step: int
    reflection_note: str | None = None
    timer_remaining_seconds: int | None = None
    timer_started_at: datetime | None = None
    timer_is_running: bool = False
    created_at: datetime | None = None
    updated_at: datetime | None = None
