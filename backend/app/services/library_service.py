import asyncio
from typing import Any

import httpx

from app.schemas.resources import ResourceItemResponse

EMOTION_KEYWORDS: dict[str, list[str]] = {
    "тревога": ["anxiety", "worry", "panic"],
    "стресс": ["stress", "overwhelm", "pressure"],
    "выгорание": ["burnout", "exhaustion", "fatigue"],
    "ұйқы": ["sleep", "insomnia", "rest"],
    "mindfulness": ["mindful", "presence", "calm"],
}


def _infer_tags(text: str | None) -> list[str]:
    if not text:
        return []
    lowered = text.lower()
    tags: list[str] = []
    for tag, keywords in EMOTION_KEYWORDS.items():
        if any(keyword in lowered for keyword in keywords):
            tags.append(tag)
    return tags or ["жалпы"]


async def fetch_books(query: str | None = None, limit: int = 10) -> list[ResourceItemResponse]:
    q = query or "mental health"
    params = {"q": q, "limit": limit}
    async with httpx.AsyncClient(timeout=10.0) as client:
        resp = await client.get("https://openlibrary.org/search.json", params=params)
        resp.raise_for_status()
        data: dict[str, Any] = resp.json()

    items: list[ResourceItemResponse] = []
    for doc in data.get("docs", [])[:limit]:
        title = doc.get("title")
        if not title:
            continue
        description = (doc.get("first_sentence") or [""])[0] if isinstance(doc.get("first_sentence"), list) else doc.get("first_sentence")
        tags = _infer_tags(description or doc.get("subject_facet")[0] if doc.get("subject_facet") else "")
        cover_id = doc.get("cover_i")
        cover_url = f"https://covers.openlibrary.org/b/id/{cover_id}-M.jpg" if cover_id else None
        url_key = doc.get("key")
        url = f"https://openlibrary.org{url_key}" if url_key else "https://openlibrary.org"
        items.append(
            ResourceItemResponse(
                title=title,
                author=", ".join(doc.get("author_name", [])) if doc.get("author_name") else None,
                description=description,
                url=url,
                cover_url=cover_url,
                category="book",
                emotion_tags=tags,
            )
        )
    return items
