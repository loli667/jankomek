from datetime import datetime, timezone

from fastapi import APIRouter, Depends

from app.core.database import get_db
from app.core.mongo_ids import next_int_id
from app.routers.auth import get_current_user
from app.schemas.therapy import TherapyProgressUpdate, TherapyResponse
from app.services.therapy_service import get_all_practices, recommend_for_mood

router = APIRouter()


def _now_utc() -> datetime:
    return datetime.now(timezone.utc)


def _dto_to_schema(dto) -> TherapyResponse:
    return TherapyResponse(
        id=dto.id,
        category=dto.category,
        title=dto.title,
        description=dto.description,
        duration_minutes=dto.duration_minutes,
        steps=dto.steps,
    )


@router.get("/", response_model=list[TherapyResponse])
async def list_practices():
    return [_dto_to_schema(dto) for dto in get_all_practices()]


@router.get("/recommendations/{mood_score}", response_model=list[TherapyResponse])
async def recommend(mood_score: int):
    return [_dto_to_schema(dto) for dto in recommend_for_mood(mood_score)]


@router.post("/progress")
async def update_progress(
    payload: TherapyProgressUpdate,
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
):
    key = {"user_id": current_user["id"], "therapy_id": payload.therapy_id}
    existing = await db["therapy_progress"].find_one(key)
    update_doc = {
        "user_id": current_user["id"],
        "therapy_id": payload.therapy_id,
        "status": payload.status,
        "last_completed_step": payload.last_completed_step,
        "updated_at": _now_utc(),
    }
    if existing is None:
        update_doc["id"] = await next_int_id(db, "therapy_progress")
        update_doc["created_at"] = _now_utc()
        await db["therapy_progress"].insert_one(update_doc)
    else:
        await db["therapy_progress"].update_one(key, {"$set": update_doc})
    return {"detail": "Progress updated"}
