from datetime import datetime, timedelta, timezone
import secrets

from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials

from app.core.config import settings
from app.core.database import get_db
from app.core.mongo_ids import next_int_id
from app.core.security import (
    create_access_token,
    get_password_hash,
    http_bearer,
    verify_access_token,
    verify_password,
)
from app.schemas.auth import LoginRequest, PasswordResetConfirm, PasswordResetRequest, Token
from app.schemas.user import UserCreate, UserResponse
from app.services.email_service import send_email

router = APIRouter()


def _now_utc() -> datetime:
    return datetime.now(timezone.utc)


def _generate_reset_token() -> str:
    return secrets.token_urlsafe(32)


def _expiry_time() -> datetime:
    return _now_utc() + timedelta(minutes=settings.PASSWORD_RESET_EXP_MINUTES)


def _user_public(user_doc: dict) -> dict:
    return {
        "id": user_doc["id"],
        "email": user_doc["email"],
        "full_name": user_doc.get("full_name"),
        "age": user_doc.get("age"),
        "emergency_phone": user_doc.get("emergency_phone"),
        "created_at": user_doc.get("created_at", _now_utc()),
    }


async def _get_user_by_email(db, email: str) -> dict | None:
    return await db["users"].find_one({"email": email})


@router.post("/register", response_model=UserResponse, status_code=status.HTTP_201_CREATED)
async def register_user(user_in: UserCreate, db=Depends(get_db)) -> dict:
    if await _get_user_by_email(db, user_in.email):
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Email already registered")

    user_id = await next_int_id(db, "users")
    doc = {
        "id": user_id,
        "email": user_in.email,
        "hashed_password": get_password_hash(user_in.password),
        "full_name": user_in.full_name,
        "age": user_in.age,
        "emergency_phone": user_in.emergency_phone,
        "created_at": _now_utc(),
    }
    await db["users"].insert_one(doc)
    return _user_public(doc)


@router.post("/login", response_model=Token)
async def login(data: LoginRequest, db=Depends(get_db)) -> Token:
    user = await _get_user_by_email(db, data.email)
    if not user or not verify_password(data.password, user.get("hashed_password", "")):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Incorrect email or password")
    token = create_access_token(user["email"])
    return Token(access_token=token)


async def get_current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(http_bearer),
    db=Depends(get_db),
) -> dict:
    email = verify_access_token(credentials)
    user = await _get_user_by_email(db, email)
    if not user:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="User not found")
    return user


@router.post("/password/reset-request")
async def request_password_reset(payload: PasswordResetRequest, db=Depends(get_db)) -> dict[str, str]:
    user = await _get_user_by_email(db, payload.email)
    if user:
        await db["password_reset_tokens"].delete_many({"user_id": user["id"]})

        token_value = _generate_reset_token()
        reset_doc = {
            "user_id": user["id"],
            "token": token_value,
            "expires_at": _expiry_time(),
            "created_at": _now_utc(),
        }
        await db["password_reset_tokens"].insert_one(reset_doc)

        body = (
            "JanKomek құпиясөзін жаңарту үшін төмендегі токенді қолданыңыз:\n\n"
            f"{token_value}\n\n"
            f"Токен {settings.PASSWORD_RESET_EXP_MINUTES} минут ішінде жарамды."
        )
        send_email("JanKomek — Құпиясөзді қалпына келтіру", user["email"], body)
    return {"detail": "Егер email тіркелсе, нұсқаулар жіберілді"}


@router.post("/password/reset")
async def reset_password(payload: PasswordResetConfirm, db=Depends(get_db)) -> dict[str, str]:
    token_entry = await db["password_reset_tokens"].find_one({"token": payload.token})
    if not token_entry:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Token жарамсыз немесе ескірген")
    if token_entry.get("expires_at") and token_entry["expires_at"] < _now_utc():
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Token жарамсыз немесе ескірген")

    user = await db["users"].find_one({"id": token_entry["user_id"]})
    if not user:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="User not found")

    await db["users"].update_one(
        {"id": user["id"]},
        {"$set": {"hashed_password": get_password_hash(payload.new_password)}},
    )
    await db["password_reset_tokens"].delete_one({"token": payload.token})
    return {"detail": "Құпиясөз жаңартылды"}
