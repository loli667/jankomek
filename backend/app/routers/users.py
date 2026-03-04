from fastapi import APIRouter, Depends, HTTPException, Response, status

from app.core.database import get_db
from app.core.security import get_password_hash, verify_password
from app.routers.auth import get_current_user
from app.schemas.auth import ChangePasswordRequest
from app.schemas.user import (
    UserExportResponse,
    UserOnboardingUpdate,
    UserResponse,
    UserUpdate,
)
from app.services.user_support_service import (
    build_export_payload,
    build_personal_plan,
    user_public,
)

router = APIRouter()


@router.get("/me", response_model=UserResponse)
async def get_profile(current_user: dict = Depends(get_current_user)) -> dict:
    return user_public(current_user)


@router.patch("/me", response_model=UserResponse)
async def update_profile(
    payload: UserUpdate,
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
) -> dict:
    updates = payload.model_dump(exclude_unset=True)
    if "focus_areas" in updates or "support_goals" in updates or "preferred_check_in_time" in updates:
        focus_areas = updates.get("focus_areas", current_user.get("focus_areas", []))
        support_goals = updates.get("support_goals", current_user.get("support_goals", []))
        preferred_check_in_time = updates.get(
            "preferred_check_in_time",
            current_user.get("preferred_check_in_time"),
        )
        updates["personal_plan"] = build_personal_plan(
            focus_areas,
            support_goals,
            preferred_check_in_time,
        )

    if updates:
        await db["users"].update_one({"id": current_user["id"]}, {"$set": updates})
        current_user.update(updates)
    return user_public(current_user)


@router.post("/me/onboarding", response_model=UserResponse)
async def complete_onboarding(
    payload: UserOnboardingUpdate,
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
) -> dict:
    personal_plan = build_personal_plan(
        payload.focus_areas,
        payload.support_goals,
        payload.preferred_check_in_time,
    )
    updates = {
        "focus_areas": payload.focus_areas,
        "support_goals": payload.support_goals,
        "preferred_check_in_time": payload.preferred_check_in_time,
        "coping_strategies": payload.coping_strategies,
        "personal_plan": personal_plan,
        "privacy_version": payload.privacy_version,
        "onboarding_completed": True,
    }
    await db["users"].update_one({"id": current_user["id"]}, {"$set": updates})
    current_user.update(updates)
    return user_public(current_user)


@router.get("/me/export", response_model=UserExportResponse)
async def export_my_data(
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
) -> dict:
    user_id = current_user["id"]
    mood_entries = await db["mood_entries"].find({"user_id": user_id}).sort("created_at", -1).to_list(None)
    self_checkins = await db["self_checkins"].find({"user_id": user_id}).sort("created_at", -1).to_list(None)
    chat_messages = await db["chat_messages"].find({"user_id": user_id}).sort("created_at", -1).to_list(None)
    therapy_progress = (
        await db["therapy_progress"].find({"user_id": user_id}).sort("updated_at", -1).to_list(None)
    )
    return build_export_payload(
        current_user,
        mood_entries=mood_entries,
        self_checkins=self_checkins,
        chat_messages=chat_messages,
        therapy_progress=therapy_progress,
    )


@router.delete("/me", status_code=status.HTTP_204_NO_CONTENT)
async def delete_account(
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
) -> Response:
    user_id = current_user["id"]
    await db["users"].delete_one({"id": user_id})
    await db["mood_entries"].delete_many({"user_id": user_id})
    await db["self_checkins"].delete_many({"user_id": user_id})
    await db["chat_messages"].delete_many({"user_id": user_id})
    await db["therapy_progress"].delete_many({"user_id": user_id})
    await db["password_reset_tokens"].delete_many({"user_id": user_id})
    return Response(status_code=status.HTTP_204_NO_CONTENT)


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
