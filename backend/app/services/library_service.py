from typing import Any

import httpx

from app.schemas.resources import ResourceItemResponse

GENERAL_TAG = "\u0436\u0430\u043b\u043f\u044b"

MOOD_SEARCH_TERMS: dict[str, tuple[str, list[str]]] = {
    "\u043c\u0430\u0437\u0430\u0441\u044b\u0437\u0434\u044b\u049b": (
        "anxiety mental health books",
        ["anxiety", "worry", "panic", "fear", "calm"],
    ),
    "\u043a\u04af\u0439\u0437\u0435\u043b\u0456\u0441": (
        "stress management mental health books",
        ["stress", "pressure", "overwhelm", "burnout", "balance"],
    ),
    "\u049b\u0430\u0436\u0443": (
        "burnout recovery emotional exhaustion books",
        ["burnout", "fatigue", "exhaustion", "recovery", "energy"],
    ),
    "\u04b1\u0439\u049b\u044b": (
        "sleep anxiety insomnia books",
        ["sleep", "insomnia", "rest", "night", "recovery"],
    ),
    "\u0437\u0435\u0439\u0456\u043d": (
        "mindfulness calm self care books",
        ["mindfulness", "presence", "meditation", "focus", "calm"],
    ),
}

MOOD_ALIASES: dict[str, str] = {
    "\u043c\u0430\u0437\u0430\u0441\u044b\u0437\u0434\u044b\u049b": "\u043c\u0430\u0437\u0430\u0441\u044b\u0437\u0434\u044b\u049b",
    "anxiety": "\u043c\u0430\u0437\u0430\u0441\u044b\u0437\u0434\u044b\u049b",
    "\u043a\u04af\u0439\u0437\u0435\u043b\u0456\u0441": "\u043a\u04af\u0439\u0437\u0435\u043b\u0456\u0441",
    "stress": "\u043a\u04af\u0439\u0437\u0435\u043b\u0456\u0441",
    "\u049b\u0430\u0436\u0443": "\u049b\u0430\u0436\u0443",
    "burnout": "\u049b\u0430\u0436\u0443",
    "\u04b1\u0439\u049b\u044b": "\u04b1\u0439\u049b\u044b",
    "sleep": "\u04b1\u0439\u049b\u044b",
    "\u0437\u0435\u0439\u0456\u043d": "\u0437\u0435\u0439\u0456\u043d",
    "mindfulness": "\u0437\u0435\u0439\u0456\u043d",
}

FALLBACK_BOOKS: list[dict[str, Any]] = [
    {
        "title": "The Anxiety and Phobia Workbook",
        "author": "Edmund J. Bourne",
        "description": "\u041c\u0430\u0437\u0430\u0441\u044b\u0437\u0434\u044b\u049b\u043f\u0435\u043d \u043a\u04af\u0440\u0435\u0441\u0443, \u0434\u0435\u043d\u0435 \u0431\u0435\u043b\u0433\u0456\u043b\u0435\u0440\u0456\u043d \u0442\u04af\u0441\u0456\u043d\u0443 \u0436\u04d9\u043d\u0435 \u043a\u04af\u043d\u0434\u0435\u043b\u0456\u043a\u0442\u0456 \u04b1\u0441\u0430\u049b \u049b\u0430\u0434\u0430\u043c\u0434\u0430\u0440\u043c\u0435\u043d \u0436\u0435\u04a3\u0456\u043b\u0434\u0435\u0442\u0443 \u0442\u04d9\u0441\u0456\u043b\u0434\u0435\u0440\u0456.",
        "url": "https://openlibrary.org/search?q=The+Anxiety+and+Phobia+Workbook",
        "emotion_tags": ["\u043c\u0430\u0437\u0430\u0441\u044b\u0437\u0434\u044b\u049b"],
    },
    {
        "title": "DARE",
        "author": "Barry McDonagh",
        "description": "\u041c\u0430\u0437\u0430\u0441\u044b\u0437\u0434\u044b\u049b \u043c\u0435\u043d \u043f\u0430\u043d\u0438\u043a\u0430\u043d\u044b\u043d \u0430\u043b\u0434\u044b\u043d\u0434\u0430 \u0436\u04af\u0439\u0435\u043b\u0456 \u049b\u0430\u0434\u0430\u043c \u0436\u0430\u0441\u0430\u0443\u0493\u0430 \u043a\u04e9\u043c\u0435\u043a\u0442\u0435\u0441\u0435\u0442\u0456\u043d \u0436\u0435\u04a3\u0456\u043b \u0442\u0456\u043b\u0434\u0435\u0433\u0456 \u043a\u0456\u0442\u0430\u043f.",
        "url": "https://openlibrary.org/search?q=DARE+Barry+McDonagh",
        "emotion_tags": ["\u043c\u0430\u0437\u0430\u0441\u044b\u0437\u0434\u044b\u049b"],
    },
    {
        "title": "Why Has Nobody Told Me This Before?",
        "author": "Julie Smith",
        "description": "\u041a\u04af\u0439\u0437\u0435\u043b\u0456\u0441, \u043c\u0430\u0437\u0430\u0441\u044b\u0437\u0434\u044b\u049b \u0436\u04d9\u043d\u0435 \u043a\u04af\u043d\u0434\u0435\u043b\u0456\u043a\u0442\u0456 \u0436\u04af\u043a\u0442\u0435\u043c\u0435\u043d\u0456 \u0440\u0435\u0442\u0442\u0435\u0443\u0433\u0435 \u0430\u0440\u043d\u0430\u043b\u0493\u0430\u043d \u0430\u043d\u044b\u049b \u04d9\u0440\u0456 \u043f\u0430\u0439\u0434\u0430\u043b\u044b \u0430\u0434\u0432\u0438\u0441\u0442\u0435\u0440.",
        "url": "https://openlibrary.org/search?q=Why+Has+Nobody+Told+Me+This+Before+Julie+Smith",
        "emotion_tags": ["\u043a\u04af\u0439\u0437\u0435\u043b\u0456\u0441", "\u043c\u0430\u0437\u0430\u0441\u044b\u0437\u0434\u044b\u049b"],
    },
    {
        "title": "Burnout",
        "author": "Emily Nagoski, Amelia Nagoski",
        "description": "\u0428\u0430\u0440\u0448\u0430\u0443, \u044d\u043c\u043e\u0446\u0438\u044f\u043b\u044b\u049b \u0442\u04af\u0433\u0435\u0441\u0456\u043b\u0443 \u0436\u04d9\u043d\u0435 \u049b\u0430\u0436\u0443 \u043a\u0435\u0437\u0456\u043d\u0434\u0435 \u04e9\u0437\u0456\u04a3\u0434\u0456 \u049b\u0430\u043b\u0430\u0439 \u049b\u043e\u043b\u0434\u0430\u0443\u0493\u0430 \u0431\u043e\u043b\u0430\u0442\u044b\u043d\u044b \u0442\u0443\u0440\u0430\u043b\u044b.",
        "url": "https://openlibrary.org/search?q=Burnout+Emily+Nagoski",
        "emotion_tags": ["\u049b\u0430\u0436\u0443", "\u043a\u04af\u0439\u0437\u0435\u043b\u0456\u0441"],
    },
    {
        "title": "Set Boundaries, Find Peace",
        "author": "Nedra Glover Tawwab",
        "description": "\u041a\u04af\u0439\u0437\u0435\u043b\u0456\u0441 \u043f\u0435\u043d \u0430\u0440\u0442\u044b\u049b \u0436\u04af\u043a\u0442\u0435\u043c\u0435\u043d\u0456 \u0430\u0437\u0430\u0439\u0442\u0443 \u04af\u0448\u0456\u043d \u0448\u0435\u043a\u0430\u0440\u0430 \u049b\u043e\u044e\u0434\u044b \u04af\u0439\u0440\u0435\u0442\u0435\u0434\u0456.",
        "url": "https://openlibrary.org/search?q=Set+Boundaries+Find+Peace",
        "emotion_tags": ["\u043a\u04af\u0439\u0437\u0435\u043b\u0456\u0441"],
    },
    {
        "title": "The Sleep Solution",
        "author": "W. Chris Winter",
        "description": "\u04b0\u0439\u049b\u044b \u0440\u0435\u0436\u0438\u043c\u0456\u043d \u0442\u04af\u0437\u0435\u0443\u0433\u0435, \u0442\u04af\u043d\u0433\u0456 \u043c\u0430\u0437\u0430\u0441\u044b\u0437\u0434\u044b\u049b\u0442\u044b \u0430\u0437\u0430\u0439\u0442\u0443\u0493\u0430 \u0436\u04d9\u043d\u0435 \u0434\u0435\u043c\u0430\u043b\u044b\u0441\u0442\u044b \u0436\u0430\u049b\u0441\u0430\u0440\u0442\u0443\u0493\u0430 \u0431\u0430\u0493\u044b\u0442\u0442\u0430\u043b\u0493\u0430\u043d.",
        "url": "https://openlibrary.org/search?q=The+Sleep+Solution",
        "emotion_tags": ["\u04b1\u0439\u049b\u044b"],
    },
    {
        "title": "Good Morning, I Love You",
        "author": "Shauna Shapiro",
        "description": "\u0417\u0435\u0439\u0456\u043d\u0434\u0456 \u0436\u0430\u0442\u0442\u044b\u049b\u0442\u044b\u0440\u0443 \u043c\u0435\u043d \u04e9\u0437\u0456\u04a3\u0435 \u0436\u04b1\u043c\u0441\u0430\u049b \u049b\u0430\u0440\u0430\u0443\u0434\u044b \u049b\u0430\u043b\u044b\u043f\u0442\u0430\u0441\u0442\u044b\u0440\u0430\u0442\u044b\u043d \u043a\u0456\u0442\u0430\u043f.",
        "url": "https://openlibrary.org/search?q=Good+Morning+I+Love+You+Shauna+Shapiro",
        "emotion_tags": ["\u0437\u0435\u0439\u0456\u043d"],
    },
    {
        "title": "Wherever You Go, There You Are",
        "author": "Jon Kabat-Zinn",
        "description": "\u041a\u04af\u043d\u0434\u0435\u043b\u0456\u043a\u0442\u0456 \u04e9\u043c\u0456\u0440\u0434\u0435 \u0437\u0435\u0439\u0456\u043d\u0434\u0456 \u0436\u0430\u0442\u0442\u044b\u049b\u0442\u044b\u0440\u0443\u0434\u044b\u04a3 \u049b\u0430\u0440\u0430\u043f\u0430\u0439\u044b\u043c \u0436\u043e\u043b\u0434\u0430\u0440\u044b.",
        "url": "https://openlibrary.org/search?q=Wherever+You+Go+There+You+Are",
        "emotion_tags": ["\u0437\u0435\u0439\u0456\u043d"],
    },
]


def _normalize_mood(query: str | None) -> str | None:
    if not query:
        return None

    normalized = query.strip().lower()
    return MOOD_ALIASES.get(normalized, normalized or None)


def _resolve_search_query(query: str | None) -> tuple[str, str | None]:
    mood = _normalize_mood(query)
    if mood in MOOD_SEARCH_TERMS:
        return MOOD_SEARCH_TERMS[mood][0], mood
    if mood:
        return f"{mood} mental health books", mood
    return "mental health self care books", None


def _infer_tags(text: str | None, mood: str | None = None) -> list[str]:
    tags: list[str] = []
    lowered = (text or "").lower()

    for candidate, (_, keywords) in MOOD_SEARCH_TERMS.items():
        if any(keyword in lowered for keyword in keywords):
            tags.append(candidate)

    if mood and mood not in tags:
        tags.insert(0, mood)

    return tags or [mood or GENERAL_TAG]


def _extract_description(doc: dict[str, Any]) -> str | None:
    first_sentence = doc.get("first_sentence")
    if isinstance(first_sentence, list):
        for value in first_sentence:
            if isinstance(value, str) and value.strip():
                return value.strip()
    if isinstance(first_sentence, str) and first_sentence.strip():
        return first_sentence.strip()

    subjects = doc.get("subject_facet")
    if isinstance(subjects, list):
        subject_text = ", ".join(
            str(subject).strip()
            for subject in subjects[:3]
            if isinstance(subject, str) and subject.strip()
        )
        return subject_text or None

    return None


def _build_fallback_books(mood: str | None, limit: int) -> list[ResourceItemResponse]:
    if mood:
        selected = [
            item for item in FALLBACK_BOOKS if mood in item["emotion_tags"]
        ]
    else:
        selected = FALLBACK_BOOKS

    if not selected:
        selected = FALLBACK_BOOKS

    return [
        ResourceItemResponse(
            title=item["title"],
            author=item["author"],
            description=item["description"],
            url=item["url"],
            cover_url=None,
            category="book",
            emotion_tags=item["emotion_tags"],
        )
        for item in selected[:limit]
    ]


async def fetch_books(query: str | None = None, limit: int = 10) -> list[ResourceItemResponse]:
    search_query, mood = _resolve_search_query(query)
    params = {"q": search_query, "limit": limit}

    try:
        async with httpx.AsyncClient(
            timeout=httpx.Timeout(12.0, connect=5.0)
        ) as client:
            resp = await client.get("https://openlibrary.org/search.json", params=params)
            resp.raise_for_status()
            data: dict[str, Any] = resp.json()
    except (httpx.HTTPError, ValueError):
        return _build_fallback_books(mood, limit)

    items: list[ResourceItemResponse] = []
    for doc in data.get("docs", [])[:limit]:
        title = doc.get("title")
        if not isinstance(title, str) or not title.strip():
            continue

        description = _extract_description(doc)
        cover_id = doc.get("cover_i")
        cover_url = f"https://covers.openlibrary.org/b/id/{cover_id}-M.jpg" if cover_id else None
        url_key = doc.get("key")
        url = f"https://openlibrary.org{url_key}" if url_key else "https://openlibrary.org"
        author_names = doc.get("author_name")

        items.append(
            ResourceItemResponse(
                title=title.strip(),
                author=", ".join(author_names) if isinstance(author_names, list) else None,
                description=description,
                url=url,
                cover_url=cover_url,
                category="book",
                emotion_tags=_infer_tags(description, mood),
            )
        )

    return items or _build_fallback_books(mood, limit)
