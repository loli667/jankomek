from datetime import datetime, timezone

from fastapi import APIRouter, Depends

from app.core.database import get_db
from app.core.mongo_ids import next_int_id
from app.routers.auth import get_current_user
from app.schemas.chat import ChatMessageResponse, ChatRequest
from app.services.gemini_service import generate_response
from app.utils.crisis_detection import detect_crisis

router = APIRouter()


def _now_utc() -> datetime:
    return datetime.now(timezone.utc)


def _message_public(doc: dict) -> dict:
    return {
        "id": doc["id"],
        "role": doc["role"],
        "content": doc["content"],
        "created_at": doc.get("created_at"),
    }


@router.post("/", response_model=ChatMessageResponse)
async def chat_with_ai(
    payload: ChatRequest,
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
):
    user_msg_id = await next_int_id(db, "chat_messages")
    user_doc = {
        "id": user_msg_id,
        "user_id": current_user["id"],
        "role": "user",
        "content": payload.message,
        "created_at": _now_utc(),
    }
    await db["chat_messages"].insert_one(user_doc)

    ai_reply = await generate_response(payload.message)
    if detect_crisis(payload.message):
        ai_reply += "\nМен сізді тыңдаймын. Қажет болса 111 сенім телефонына хабарласыңыз немесе маманға жүгініңіз."

    assistant_id = await next_int_id(db, "chat_messages")
    assistant_doc = {
        "id": assistant_id,
        "user_id": current_user["id"],
        "role": "assistant",
        "content": ai_reply,
        "created_at": _now_utc(),
    }
    await db["chat_messages"].insert_one(assistant_doc)
    return _message_public(assistant_doc)
