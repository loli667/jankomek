from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, Query, status

from app.core.config import settings
from app.core.database import get_db
from app.core.mongo_ids import next_int_id
from app.routers.auth import get_current_user
from app.schemas.chat import ChatMessageResponse, ChatRequest
from app.services.gemini_service import generate_response
from app.utils.crisis_detection import detect_crisis

router = APIRouter()


def _now_utc() -> datetime:
    return datetime.now(timezone.utc)


def _sanitize_support_actions(value: object) -> list[dict[str, str]]:
    if not isinstance(value, list):
        return []

    actions: list[dict[str, str]] = []
    for item in value:
        if not isinstance(item, dict):
            continue
        label = item.get("label")
        kind = item.get("kind")
        payload = item.get("payload")
        if not isinstance(label, str) or not label.strip():
            continue
        if not isinstance(kind, str) or not kind.strip():
            continue
        action: dict[str, str] = {
            "label": label.strip(),
            "kind": kind.strip(),
        }
        if isinstance(payload, str) and payload.strip():
            action["payload"] = payload.strip()
        actions.append(action)
    return actions


def _build_support_actions(*, detected_crisis: bool) -> list[dict[str, str]]:
    if detected_crisis:
        return [
            {"label": "Дағдарыс режимін ашу", "kind": "route", "payload": "/crisis"},
            {"label": "Тынысты баяулату", "kind": "tool", "payload": "breathing"},
            {"label": "Біреуге жазу", "kind": "tool", "payload": "reach_out"},
        ]
    return [
        {"label": "Әрі қарай айту", "kind": "reply", "payload": "talk_more"},
        {"label": "Сабырлануға көмектесу", "kind": "tool", "payload": "breathing"},
        {"label": "Шағын жоспар құру", "kind": "reply", "payload": "plan_next_step"},
    ]


def _message_public(doc: dict) -> dict:
    return {
        "id": doc["id"],
        "role": doc["role"],
        "content": doc["content"],
        "created_at": doc.get("created_at") or _now_utc(),
        "detected_crisis": bool(doc.get("detected_crisis", False)),
        "support_actions": _sanitize_support_actions(doc.get("support_actions")),
    }


async def _fetch_recent_history(db, user_id: int, limit: int) -> list[dict[str, str]]:
    cursor = (
        db["chat_messages"]
        .find({"user_id": user_id})
        .sort("created_at", -1)
        .limit(limit)
    )
    docs = await cursor.to_list(length=limit)
    docs.reverse()
    return [
        {
            "role": str(doc.get("role", "")),
            "content": str(doc.get("content", "")),
        }
        for doc in docs
        if doc.get("role") in {"user", "assistant"} and doc.get("content")
    ]


@router.get("/", response_model=list[ChatMessageResponse])
async def list_chat_messages(
    limit: int = Query(30, ge=1, le=100),
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
):
    cursor = (
        db["chat_messages"]
        .find({"user_id": current_user["id"]})
        .sort("created_at", -1)
        .limit(limit)
    )
    docs = await cursor.to_list(length=limit)
    docs.reverse()
    return [_message_public(doc) for doc in docs]


@router.post("/", response_model=ChatMessageResponse)
async def chat_with_ai(
    payload: ChatRequest,
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
):
    message = payload.message.strip()
    if not message:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Хабарлама бос болмауы керек",
        )

    history = await _fetch_recent_history(db, current_user["id"], settings.CHAT_HISTORY_LIMIT)

    user_msg_id = await next_int_id(db, "chat_messages")
    user_doc = {
        "id": user_msg_id,
        "user_id": current_user["id"],
        "role": "user",
        "content": message,
        "created_at": _now_utc(),
    }
    await db["chat_messages"].insert_one(user_doc)

    crisis_flag = detect_crisis(message)
    ai_reply = await generate_response(message, history)
    if crisis_flag:
        ai_reply += (
            "\n\nСізге дәл қазір адамнан тікелей қолдау қажет болуы мүмкін. Дағдарыс режимін ашыңыз, "
            "сенімді адамға хабарласыңыз немесе өзіңізге зиян келтіру қаупі болса шұғыл көмекке жүгініңіз."
        )

    assistant_id = await next_int_id(db, "chat_messages")
    assistant_doc = {
        "id": assistant_id,
        "user_id": current_user["id"],
        "role": "assistant",
        "content": ai_reply,
        "created_at": _now_utc(),
        "detected_crisis": crisis_flag,
        "support_actions": _build_support_actions(detected_crisis=crisis_flag),
    }
    await db["chat_messages"].insert_one(assistant_doc)
    return _message_public(assistant_doc)
