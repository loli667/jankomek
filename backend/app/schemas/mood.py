from datetime import date, datetime
from typing import Any

from pydantic import BaseModel, Field, field_validator

from app.schemas.validation import normalize_optional_text, normalize_string_list


class MoodEntryBase(BaseModel):
    mood_score: int = Field(ge=1, le=5)
    note: str | None = None
    emotion_label: str | None = None
    energy_level: int | None = Field(default=None, ge=1, le=5)
    sleep_hours: float | None = Field(default=None, ge=0, le=24)
    triggers: list[str] = Field(default_factory=list)
    helpful_action: str | None = None

    @field_validator("note", "emotion_label", "helpful_action", mode="before")
    @classmethod
    def normalize_text_fields(cls, value: str | None) -> str | None:
        return normalize_optional_text(value)

    @field_validator("triggers", mode="before")
    @classmethod
    def validate_triggers(cls, value: Any) -> list[str]:
        return normalize_string_list(
            value,
            field_label="Триггерлер",
            max_items=5,
            max_length=32,
        )


class MoodEntryCreate(MoodEntryBase):
    pass


class MoodEntryResponse(MoodEntryBase):
    id: int
    sentiment: str
    entry_date: date
    created_at: datetime

    class Config:
        from_attributes = True
