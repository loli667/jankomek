from datetime import datetime, timezone

from fastapi import APIRouter, Depends

from app.core.database import get_db
from app.core.mongo_ids import next_int_id
from app.routers.auth import get_current_user
from app.schemas.therapy import (
    TherapyProgressResponse,
    TherapyProgressUpdate,
    TherapyResponse,
)
from app.services.therapy_service import get_all_practices, recommend_for_context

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
        recommended_reason=dto.recommended_reason,
    )


def _progress_to_schema(doc: dict) -> TherapyProgressResponse:
    return TherapyProgressResponse(
        therapy_id=int(doc["therapy_id"]),
        status=str(doc.get("status", "not_started")),
        last_completed_step=int(doc.get("last_completed_step", 0)),
        reflection_note=doc.get("reflection_note"),
        timer_remaining_seconds=doc.get("timer_remaining_seconds"),
        timer_started_at=doc.get("timer_started_at"),
        timer_is_running=bool(doc.get("timer_is_running", False)),
        created_at=doc.get("created_at"),
        updated_at=doc.get("updated_at"),
    )


@router.get("/", response_model=list[TherapyResponse])
async def list_practices():
    return [_dto_to_schema(dto) for dto in get_all_practices()]


@router.get("/recommendations/{mood_score}", response_model=list[TherapyResponse])
async def recommend(
    mood_score: int,
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
):
    recent_entries = (
        await db["mood_entries"]
        .find({"user_id": current_user["id"]})
        .sort("created_at", -1)
        .limit(5)
        .to_list(length=5)
    )
    recent_triggers = [
        trigger
        for entry in recent_entries
        for trigger in entry.get("triggers", [])
        if isinstance(trigger, str) and trigger
    ]
    top_trigger = recent_triggers[0] if recent_triggers else None
    return [
        _dto_to_schema(dto)
        for dto in recommend_for_context(
            mood_score,
            focus_areas=list(current_user.get("focus_areas", [])),
            top_trigger=top_trigger,
        )
    ]


@router.get("/progress/{therapy_id}", response_model=TherapyProgressResponse | None)
async def get_progress(
    therapy_id: int,
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
):
    doc = await db["therapy_progress"].find_one(
        {"user_id": current_user["id"], "therapy_id": therapy_id}
    )
    if doc is None:
        return None
    return _progress_to_schema(doc)


@router.post("/progress", response_model=TherapyProgressResponse)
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
        "reflection_note": payload.reflection_note,
        "timer_remaining_seconds": payload.timer_remaining_seconds,
        "timer_started_at": payload.timer_started_at,
        "timer_is_running": payload.timer_is_running,
        "updated_at": _now_utc(),
    }
    if existing is None:
        update_doc["id"] = await next_int_id(db, "therapy_progress")
        update_doc["created_at"] = _now_utc()
        await db["therapy_progress"].insert_one(update_doc)
        saved_doc = update_doc
    else:
        await db["therapy_progress"].update_one(key, {"$set": update_doc})
        saved_doc = {**existing, **update_doc}
    return _progress_to_schema(saved_doc)
