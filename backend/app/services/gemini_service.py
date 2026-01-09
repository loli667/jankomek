import httpx

from app.core.config import settings
from app.utils.fallback_ai import fallback_reply

GEMINI_ENDPOINT = "https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"


async def _call_gemini(prompt: str) -> str | None:
    if not settings.GEMINI_API_KEY:
        return None

    url = GEMINI_ENDPOINT.format(model=settings.GEMINI_MODEL)
    headers = {"Content-Type": "application/json"}
    params = {"key": settings.GEMINI_API_KEY}
    payload = {
        "contents": [
            {
                "parts": [
                    {
                        "text": prompt,
                    }
                ]
            }
        ]
    }

    async with httpx.AsyncClient(timeout=15) as client:
        response = await client.post(url, params=params, json=payload)
        if response.status_code >= 400:
            return None
        data = response.json()
        candidates = data.get("candidates", [])
        if not candidates:
            return None
        return candidates[0].get("content", {}).get("parts", [{}])[0].get("text")


async def generate_response(message: str) -> str:
    prompt = (
        "Сен жанашыр қазақтілді виртуалды терапевтсің. Диагноз қойма, "
        "қолдау көрсетіп, рефлексиялық сұрақ қой. Пайдаланушы: " + message
    )
    ai_response = await _call_gemini(prompt)
    return ai_response or fallback_reply(message)


async def generate_summary(summary_prompt: str) -> str:
    ai_response = await _call_gemini(summary_prompt)
    return ai_response or "Соңғы күндері көңіл-күйіңіздегі өзгерістерді бақылауды жалғастырыңыз."
