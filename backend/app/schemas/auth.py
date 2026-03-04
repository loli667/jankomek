from typing import Literal

from pydantic import BaseModel, EmailStr, ValidationInfo, field_validator

from app.schemas.validation import (
    normalize_email,
    same_passwords_forbidden,
    validate_login_password,
    validate_password_rules,
)


class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"


class LoginRequest(BaseModel):
    email: EmailStr
    password: str

    @field_validator("email", mode="before")
    @classmethod
    def normalize_email_value(cls, value: str) -> str:
        return normalize_email(value)

    @field_validator("password")
    @classmethod
    def validate_password_value(cls, value: str) -> str:
        return validate_login_password(value)


class PasswordResetRequest(BaseModel):
    email: EmailStr

    @field_validator("email", mode="before")
    @classmethod
    def normalize_email_value(cls, value: str) -> str:
        return normalize_email(value)


class PasswordResetRequestResponse(BaseModel):
    detail: str
    delivery: Literal["email", "in_app", "none"] = "none"
    reset_token: str | None = None
    expires_in_minutes: int | None = None


class PasswordResetConfirm(BaseModel):
    token: str
    new_password: str

    @field_validator("token")
    @classmethod
    def validate_token_value(cls, value: str) -> str:
        normalized = value.strip()
        if not normalized:
            raise ValueError("Қалпына келтіру коды міндетті")
        return normalized

    @field_validator("new_password")
    @classmethod
    def validate_new_password(cls, value: str) -> str:
        return validate_password_rules(value, field_label="Жаңа құпиясөз")


class ChangePasswordRequest(BaseModel):
    current_password: str
    new_password: str

    @field_validator("current_password")
    @classmethod
    def validate_current_password(cls, value: str) -> str:
        return validate_login_password(value)

    @field_validator("new_password")
    @classmethod
    def validate_new_password(cls, value: str, info: ValidationInfo) -> str:
        validated = validate_password_rules(value, field_label="Жаңа құпиясөз")
        return same_passwords_forbidden(validated, info)
