from datetime import date, datetime, timezone

from fastapi import APIRouter, Depends

from app.core.database import get_db
from app.core.mongo_ids import next_int_id
from app.routers.auth import get_current_user
from app.schemas.mood import MoodEntryCreate, MoodEntryResponse
from app.services.sentiment_service import analyze_sentiment

router = APIRouter()


def _now_utc() -> datetime:
    return datetime.now(timezone.utc)


def _entry_public(doc: dict) -> dict:
    return {
        "id": doc["id"],
        "mood_score": doc["mood_score"],
        "note": doc.get("note"),
        "emotion_label": doc.get("emotion_label"),
        "energy_level": doc.get("energy_level"),
        "sleep_hours": doc.get("sleep_hours"),
        "triggers": list(doc.get("triggers", [])),
        "helpful_action": doc.get("helpful_action"),
        "sentiment": doc.get("sentiment", "neutral"),
        "entry_date": doc.get("entry_date"),
        "created_at": doc.get("created_at"),
    }


@router.get("/", response_model=list[MoodEntryResponse])
async def get_moods(db=Depends(get_db), current_user: dict = Depends(get_current_user)):
    cursor = db["mood_entries"].find({"user_id": current_user["id"]}).sort(
        [("entry_date", -1), ("created_at", -1)]
    )
    entries: list[dict] = []
    async for doc in cursor:
        entries.append(_entry_public(doc))
    return entries


@router.post("/", response_model=MoodEntryResponse)
async def create_mood(
    payload: MoodEntryCreate,
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
):
    sentiment = analyze_sentiment(payload.note)
    entry_id = await next_int_id(db, "mood_entries")
    doc = {
        "id": entry_id,
        "user_id": current_user["id"],
        "mood_score": payload.mood_score,
        "note": payload.note,
        "emotion_label": payload.emotion_label,
        "energy_level": payload.energy_level,
        "sleep_hours": payload.sleep_hours,
        "triggers": payload.triggers,
        "helpful_action": payload.helpful_action,
        "sentiment": sentiment,
        "entry_date": date.today().isoformat(),
        "created_at": _now_utc(),
    }
    await db["mood_entries"].insert_one(doc)
    return _entry_public(doc)
