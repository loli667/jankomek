from datetime import date, datetime
from statistics import mean

from app.schemas.analytics import AnalyticsSummary, MoodTrendPoint
from app.services.gemini_service import generate_summary

SUMMARY_RELEASE_HOUR = 21  # 21:00-де AI қорытындысы қолжетімді


def _as_date(value) -> date | None:
    if value is None:
        return None
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, str):
        try:
            return datetime.fromisoformat(value).date()
        except ValueError:
            try:
                return datetime.strptime(value, "%Y-%m-%d").date()
            except ValueError:
                return None
    return None


async def build_mood_summary(entries: list[dict]) -> AnalyticsSummary:
    today = datetime.now().date()
    today_entries = []
    for entry in entries:
        entry_date = _as_date(entry.get("entry_date"))
        if entry_date == today:
            today_entries.append(entry)

    if not today_entries:
        return AnalyticsSummary(
            average_mood=0,
            trend=[],
            ai_summary="Бүгін жазба жоқ. Көңіл-күй шкаласынан бір жазба қосып көріңіз.",
        )

    def created_at_key(item: dict):
        return item.get("created_at") or datetime.min

    trend = [
        MoodTrendPoint(
            entry_date=_as_date(entry.get("entry_date")) or today,
            mood_score=int(entry.get("mood_score", 0)),
            sentiment=str(entry.get("sentiment", "neutral")),
        )
        for entry in sorted(today_entries, key=created_at_key, reverse=False)
    ]
    average_mood = mean(int(entry.get("mood_score", 0)) for entry in today_entries)

    now = datetime.now()
    if now.hour < SUMMARY_RELEASE_HOUR:
        return AnalyticsSummary(
            average_mood=average_mood,
            trend=trend,
            ai_summary="AI қорытындысы 21:00-де жаңартылады. Жазбаларды жалғастыра беріңіз.",
        )

    detail_parts = []
    for entry in today_entries:
        date_value = entry.get("entry_date") or today.isoformat()
        note = entry.get("note")
        note_part = f", жазба: {note}" if note else ""
        detail_parts.append(f"{date_value} {entry.get('mood_score')}/5{note_part}")
    summary_prompt = (
        "Пайдаланушының бүгінгі көңіл-күй деректері: "
        + "; ".join(detail_parts)
        + ". Күнді қорытындылайтын, қамқорлыққа толы қысқа хабарлама жаз."
    )
    ai_summary = await generate_summary(summary_prompt)
    return AnalyticsSummary(average_mood=average_mood, trend=trend, ai_summary=ai_summary)
