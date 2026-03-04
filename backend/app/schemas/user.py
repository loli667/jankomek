from datetime import datetime
from typing import Any, Literal

from pydantic import BaseModel, EmailStr, Field, field_validator

from app.services.user_support_service import PRIVACY_VERSION
from app.schemas.validation import (
    normalize_email,
    normalize_phone,
    normalize_string_list,
    validate_age,
    validate_full_name,
    validate_password_rules,
)

CheckInTime = Literal["morning", "afternoon", "evening"]


class PlanDay(BaseModel):
    day: int = Field(ge=1, le=7)
    title: str
    description: str
    action: str


class UserResponse(BaseModel):
    id: int
    email: EmailStr
    full_name: str | None = None
    age: int | None = None
    emergency_phone: str | None = None
    created_at: datetime
    onboarding_completed: bool = False
    focus_areas: list[str] = Field(default_factory=list)
    support_goals: list[str] = Field(default_factory=list)
    preferred_check_in_time: CheckInTime | None = None
    coping_strategies: list[str] = Field(default_factory=list)
    personal_plan: list[PlanDay] = Field(default_factory=list)
    privacy_version: str | None = None

    class Config:
        from_attributes = True


class UserCreate(BaseModel):
    email: EmailStr
    password: str
    full_name: str
    age: int | None = None
    emergency_phone: str | None = None

    @field_validator("email", mode="before")
    @classmethod
    def normalize_email_value(cls, value: str) -> str:
        return normalize_email(value)

    @field_validator("full_name", mode="before")
    @classmethod
    def validate_required_full_name(cls, value: str | None) -> str:
        return validate_full_name(value, required=True)

    @field_validator("age")
    @classmethod
    def validate_age_value(cls, value: int | None) -> int | None:
        return validate_age(value)

    @field_validator("emergency_phone", mode="before")
    @classmethod
    def normalize_emergency_phone(cls, value: str | None) -> str | None:
        return normalize_phone(value)

    @field_validator("password")
    @classmethod
    def validate_password_value(cls, value: str) -> str:
        return validate_password_rules(value, field_label="Құпиясөз")


class UserUpdate(BaseModel):
    full_name: str | None = None
    age: int | None = None
    emergency_phone: str | None = None
    focus_areas: list[str] | None = None
    support_goals: list[str] | None = None
    preferred_check_in_time: CheckInTime | None = None
    coping_strategies: list[str] | None = None

    @field_validator("full_name", mode="before")
    @classmethod
    def validate_full_name_value(cls, value: str | None) -> str | None:
        return validate_full_name(value, required=False)

    @field_validator("age")
    @classmethod
    def validate_age_value(cls, value: int | None) -> int | None:
        return validate_age(value)

    @field_validator("emergency_phone", mode="before")
    @classmethod
    def normalize_emergency_phone(cls, value: str | None) -> str | None:
        return normalize_phone(value)

    @field_validator("focus_areas", mode="before")
    @classmethod
    def validate_focus_areas(cls, value: Any) -> list[str] | None:
        if value is None:
            return None
        return normalize_string_list(
            value,
            field_label="Назар аймақтары",
            max_items=4,
            max_length=32,
        )

    @field_validator("support_goals", mode="before")
    @classmethod
    def validate_support_goals(cls, value: Any) -> list[str] | None:
        if value is None:
            return None
        return normalize_string_list(
            value,
            field_label="Қолдау мақсаттары",
            max_items=4,
            max_length=32,
        )

    @field_validator("coping_strategies", mode="before")
    @classmethod
    def validate_coping_strategies(cls, value: Any) -> list[str] | None:
        if value is None:
            return None
        return normalize_string_list(
            value,
            field_label="Көмектесетін тәсілдер",
            max_items=5,
            max_length=80,
        )


class UserOnboardingUpdate(BaseModel):
    focus_areas: list[str]
    support_goals: list[str]
    preferred_check_in_time: CheckInTime
    coping_strategies: list[str] = Field(default_factory=list)
    privacy_version: str = PRIVACY_VERSION

    @field_validator("focus_areas", mode="before")
    @classmethod
    def validate_focus_areas(cls, value: Any) -> list[str]:
        return normalize_string_list(
            value,
            field_label="Назар аймақтары",
            min_items=1,
            max_items=4,
            max_length=32,
        )

    @field_validator("support_goals", mode="before")
    @classmethod
    def validate_support_goals(cls, value: Any) -> list[str]:
        return normalize_string_list(
            value,
            field_label="Қолдау мақсаттары",
            min_items=1,
            max_items=4,
            max_length=32,
        )

    @field_validator("coping_strategies", mode="before")
    @classmethod
    def validate_coping_strategies(cls, value: Any) -> list[str]:
        return normalize_string_list(
            value,
            field_label="Көмектесетін тәсілдер",
            max_items=5,
            max_length=80,
        )


class UserExportResponse(BaseModel):
    exported_at: datetime
    profile: UserResponse
    mood_entries: list[dict[str, Any]]
    self_checkins: list[dict[str, Any]]
    chat_messages: list[dict[str, Any]]
    therapy_progress: list[dict[str, Any]]
