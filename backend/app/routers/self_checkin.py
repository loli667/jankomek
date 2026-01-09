from datetime import datetime, timezone

from fastapi import APIRouter, Depends

from app.core.database import get_db
from app.core.mongo_ids import next_int_id
from app.routers.auth import get_current_user
from app.schemas.self_checkin import SelfCheckinCreate, SelfCheckinResponse

router = APIRouter()


def _now_utc() -> datetime:
    return datetime.now(timezone.utc)


def _checkin_public(doc: dict) -> dict:
    return {
        "id": doc.get("id"),
        "emotion": doc["emotion"],
        "body_state": doc.get("body_state"),
        "thought": doc.get("thought"),
        "created_at": doc.get("created_at"),
    }


@router.get("/", response_model=list[SelfCheckinResponse])
async def list_checkins(db=Depends(get_db), current_user: dict = Depends(get_current_user)):
    cursor = (
        db["self_checkins"]
        .find({"user_id": current_user["id"]})
        .sort([("created_at", -1)])
        .limit(20)
    )
    items: list[dict] = []
    async for doc in cursor:
        items.append(_checkin_public(doc))
    return items


@router.post("/", response_model=SelfCheckinResponse)
async def create_checkin(
    payload: SelfCheckinCreate,
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
):
    doc = {
        "id": await next_int_id(db, "self_checkins"),
        "user_id": current_user["id"],
        "emotion": payload.emotion,
        "body_state": payload.body_state,
        "thought": payload.thought,
        "created_at": _now_utc(),
    }
    await db["self_checkins"].insert_one(doc)
    return _checkin_public(doc)
