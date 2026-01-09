from fastapi import APIRouter, Depends, HTTPException, status

from app.core.database import get_db
from app.core.security import get_password_hash, verify_password
from app.routers.auth import get_current_user
from app.schemas.auth import ChangePasswordRequest
from app.schemas.user import UserResponse, UserUpdate

router = APIRouter()


def _user_public(user_doc: dict) -> dict:
    return {
        "id": user_doc["id"],
        "email": user_doc["email"],
        "full_name": user_doc.get("full_name"),
        "age": user_doc.get("age"),
        "emergency_phone": user_doc.get("emergency_phone"),
        "created_at": user_doc.get("created_at"),
    }


@router.get("/me", response_model=UserResponse)
async def get_profile(current_user: dict = Depends(get_current_user)) -> dict:
    return _user_public(current_user)


@router.patch("/me", response_model=UserResponse)
async def update_profile(
    payload: UserUpdate,
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
) -> dict:
    updates = payload.model_dump(exclude_unset=True)
    if updates:
        await db["users"].update_one({"id": current_user["id"]}, {"$set": updates})
        current_user.update(updates)
    return _user_public(current_user)


@router.post("/me/change-password")
async def change_password(
    payload: ChangePasswordRequest,
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
):
    if not verify_password(payload.current_password, current_user.get("hashed_password", "")):
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Қазіргі құпиясөз қате")
    await db["users"].update_one(
        {"id": current_user["id"]},
        {"$set": {"hashed_password": get_password_hash(payload.new_password)}},
    )
    return {"detail": "Құпиясөз жаңартылды"}
