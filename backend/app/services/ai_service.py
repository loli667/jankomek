import logging
from collections.abc import Sequence

import httpx

from app.core.config import settings
from app.utils.fallback_ai import fallback_reply

LOGGER = logging.getLogger(__name__)
_AI_CONFIG_LOGGED = False

GEMINI_ENDPOINT = "https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"

CHAT_SYSTEM_PROMPT = (
    "Сен қазақ тілінде жауап беретін, сабырлы диалогқа арналған қолдаушы көмекшісің. "
    "Жауаптарың табиғи болсын және әңгімедегі қазіргі контекстке сүйенсін. "
    "Диагноз қойма және өзіңді дәрігер ретінде көрсетпе. "
    "Жауап қысқа, жылы және нақты болсын: "
    "1) естігеніңді қысқаша қайтар, "
    "2) бір практикалық қадам ұсын, "
    "3) әңгімені жалғастыратын бір нақтылау сұрағын қой."
)

SUMMARY_SYSTEM_PROMPT = (
    "Сен көңіл күй жазбалары бойынша қысқа әрі қолдаушы қорытынды жасайтын көмекшісің. "
    "Жауап қазақ тілінде, 2-3 сөйлемнен тұрсын, диагнозсыз болсын "
    "және ішінде бір жұмсақ практикалық кеңес болсын."
)


def _mask_api_key(api_key: str | None) -> str:
    if not api_key:
        return "missing"
    if len(api_key) <= 8:
        return "***"
    return f"{api_key[:4]}...{api_key[-4:]}"


def _normalized_api_key() -> str | None:
    api_key = settings.GEMINI_API_KEY
    if api_key is None:
        return None

    normalized = api_key.strip()
    if not normalized:
        return None

    try:
        normalized.encode("ascii")
    except UnicodeEncodeError:
        LOGGER.warning("Gemini API key contains non-ASCII characters; using fallback AI response.")
        return None

    return normalized


def _log_ai_provider_status() -> None:
    global _AI_CONFIG_LOGGED
    if _AI_CONFIG_LOGGED:
        return

    api_key = settings.GEMINI_API_KEY
    model = settings.GEMINI_MODEL
    base_url = GEMINI_ENDPOINT.format(model=model)

    LOGGER.info(
        "AI provider initialized: provider=%s model=%s api_key=%s base_url=%s",
        "gemini",
        model,
        _mask_api_key(api_key),
        base_url,
    )
    _AI_CONFIG_LOGGED = True


def _normalize_history(history: Sequence[dict[str, str]] | None) -> list[dict[str, str]]:
    normalized: list[dict[str, str]] = []
    if not history:
        return normalized

    for item in history[-settings.CHAT_HISTORY_LIMIT :]:
        role = str(item.get("role", "")).strip().lower()
        content = str(item.get("content", "")).strip()
        if role not in {"user", "assistant"} or not content:
            continue
        normalized.append({"role": role, "content": content})
    return normalized


def _build_gemini_contents(
    user_message: str,
    history: Sequence[dict[str, str]] | None = None,
) -> list[dict[str, object]]:
    contents: list[dict[str, object]] = []
    for item in _normalize_history(history):
        contents.append(
            {
                "role": "model" if item["role"] == "assistant" else "user",
                "parts": [{"text": item["content"]}],
            }
        )

    contents.append({"role": "user", "parts": [{"text": user_message.strip()}]})
    return contents


async def _call_gemini(
    system_prompt: str,
    user_message: str,
    history: Sequence[dict[str, str]] | None = None,
) -> str | None:
    api_key = _normalized_api_key()
    if not api_key:
        return None

    url = GEMINI_ENDPOINT.format(model=settings.GEMINI_MODEL)
    headers = {"x-goog-api-key": api_key}
    payload = {
        "system_instruction": {"parts": [{"text": system_prompt}]},
        "contents": _build_gemini_contents(user_message, history),
    }

    try:
        async with httpx.AsyncClient(timeout=settings.AI_TIMEOUT_SECONDS) as client:
            response = await client.post(url, headers=headers, json=payload)
            response.raise_for_status()
    except (httpx.HTTPError, UnicodeError, ValueError) as exc:
        LOGGER.warning("Gemini request failed: %s", exc)
        return None

    data = response.json()
    candidates = data.get("candidates", [])
    if not candidates:
        return None

    parts = candidates[0].get("content", {}).get("parts", [])
    text = "\n".join(
        str(part.get("text", "")).strip()
        for part in parts
        if str(part.get("text", "")).strip()
    ).strip()
    return text or None


async def _model_call(
    system_prompt: str,
    user_message: str,
    history: Sequence[dict[str, str]] | None = None,
) -> str | None:
    _log_ai_provider_status()
    return await _call_gemini(system_prompt, user_message, history)


async def generate_response(
    message: str,
    history: Sequence[dict[str, str]] | None = None,
) -> str:
    normalized_message = message.strip()
    normalized_history = _normalize_history(history)
    ai_response = await _model_call(CHAT_SYSTEM_PROMPT, normalized_message, normalized_history)
    return ai_response or fallback_reply(normalized_message, normalized_history)


async def generate_summary(summary_prompt: str) -> str:
    ai_response = await _model_call(SUMMARY_SYSTEM_PROMPT, summary_prompt.strip())
    return ai_response or "Күйіңізді бақылауды жалғастырып, көңіл күйдегі өте шағын өзгерістерді де белгілеп жүріңіз."
