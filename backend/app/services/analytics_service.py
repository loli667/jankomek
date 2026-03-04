from collections import Counter, defaultdict
from datetime import date, datetime, timedelta
from statistics import mean

from app.schemas.analytics import (
    AnalyticsSummary,
    MoodTrendPoint,
    TriggerInsight,
    WeeklyInsightCard,
)
from app.services.ai_service import generate_summary
from app.services.user_support_service import derive_support_focus

SUMMARY_RELEASE_HOUR = 21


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


def _as_kz_trigger(value: str) -> str:
    mapping = {
        "work": "жұмыс",
        "study": "оқу",
        "sleep": "ұйқы",
        "family": "отбасы",
        "health": "денсаулық",
        "loneliness": "жалғыздық",
    }
    return mapping.get(value, value)


def _build_streak(days_with_entries: set[date]) -> int:
    today = datetime.now().date()
    streak = 0
    cursor = today
    while cursor in days_with_entries:
        streak += 1
        cursor -= timedelta(days=1)
    return streak


def _build_weekly_cards(
    weekly_average: float,
    top_trigger: str | None,
    streak_days: int,
    entries_count: int,
) -> list[WeeklyInsightCard]:
    cards: list[WeeklyInsightCard] = []
    tone = "steady" if weekly_average >= 3.5 else "support"
    cards.append(
        WeeklyInsightCard(
            title="Апталық ырғақ",
            description=(
                f"Осы аптадағы орташа көңіл күй {weekly_average:.1f}/5. Барлығы {entries_count} белгілеу жасалған."
            ),
            tone=tone,
        )
    )
    if top_trigger:
        cards.append(
            WeeklyInsightCard(
                title="Ең жиі қайталанған триггер",
                description=f"Көбіне '{_as_kz_trigger(top_trigger)}' байқалған. Оған алдын ала бір жұмсақ жауап дайындап қойыңыз.",
                tone="insight",
            )
        )
    cards.append(
        WeeklyInsightCard(
            title="Тұрақтылық",
            description=(
                f"Сізде {streak_days} күндік үздіксіз белгілеу бар. Мінсіз болудан гөрі тұрақты шағын белгілеулер пайдалырақ."
            ),
            tone="encouragement",
        )
    )
    return cards


async def build_mood_summary(entries: list[dict], user_doc: dict | None = None) -> AnalyticsSummary:
    today = datetime.now().date()
    start_date = today - timedelta(days=6)
    weekly_entries = [
        entry
        for entry in entries
        if (entry_date := _as_date(entry.get("entry_date"))) and entry_date >= start_date
    ]

    if not weekly_entries:
        return AnalyticsSummary(
            average_mood=0,
            weekly_average=0,
            entries_count=0,
            streak_days=0,
            trend=[],
            ai_summary="Әзірге белгілеу жоқ. Бүгін бір қысқа белгілеуден бастаңыз.",
            suggested_focus=derive_support_focus(user_doc.get("focus_areas") if user_doc else []),
            top_triggers=[],
            weekly_insights=[
                WeeklyInsightCard(
                    title="Жай бастаңыз",
                    description="Үлгілерді көру үшін бір қысқа белгілеу де жеткілікті.",
                    tone="support",
                )
            ],
        )

    grouped_scores: dict[date, list[int]] = defaultdict(list)
    grouped_sentiments: dict[date, list[str]] = defaultdict(list)
    trigger_counter: Counter[str] = Counter()
    for entry in weekly_entries:
        entry_date = _as_date(entry.get("entry_date"))
        if entry_date is None:
            continue
        grouped_scores[entry_date].append(int(entry.get("mood_score", 0)))
        grouped_sentiments[entry_date].append(str(entry.get("sentiment", "neutral")))
        trigger_counter.update(str(item) for item in entry.get("triggers", []) if item)

    trend: list[MoodTrendPoint] = []
    for day in sorted(grouped_scores.keys()):
        sentiments = grouped_sentiments[day]
        top_sentiment = Counter(sentiments).most_common(1)[0][0] if sentiments else "neutral"
        trend.append(
            MoodTrendPoint(
                entry_date=day,
                mood_score=round(mean(grouped_scores[day]), 2),
                sentiment=top_sentiment,
            )
        )

    today_scores = grouped_scores.get(today, [])
    average_mood = round(mean(today_scores), 2) if today_scores else round(
        mean(int(entry.get("mood_score", 0)) for entry in weekly_entries), 2
    )
    weekly_average = round(mean(int(entry.get("mood_score", 0)) for entry in weekly_entries), 2)
    top_triggers = [
        TriggerInsight(name=name, count=count)
        for name, count in trigger_counter.most_common(3)
    ]
    top_trigger = top_triggers[0].name if top_triggers else None
    streak_days = _build_streak(set(grouped_scores.keys()))
    suggested_focus = derive_support_focus(
        user_doc.get("focus_areas") if user_doc else [],
        top_trigger=top_trigger,
        average_mood=weekly_average,
    )

    now = datetime.now()
    if now.hour < SUMMARY_RELEASE_HOUR:
        ai_summary = "Апталық қорытынды кешке қарай ашылады. Күн бойындағы шағын өзгерістерді бақылауды жалғастырыңыз."
    else:
        detail_parts = []
        for point in trend:
            detail_parts.append(f"{point.entry_date.isoformat()} {point.mood_score}/5 {point.sentiment}")
        summary_prompt = (
            "Соңғы аптадағы пайдаланушы көңіл күйі деректері: "
            + "; ".join(detail_parts)
            + f". Негізгі триггер: {_as_kz_trigger(top_trigger or 'дерек жеткіліксіз')}."
            + " Бір практикалық ұсынысы бар қысқа, қолдаушы апталық қорытындыны қазақ тілінде жазыңыз."
        )
        ai_summary = await generate_summary(summary_prompt)

    return AnalyticsSummary(
        average_mood=average_mood,
        weekly_average=weekly_average,
        entries_count=len(weekly_entries),
        streak_days=streak_days,
        trend=trend,
        ai_summary=ai_summary,
        suggested_focus=suggested_focus,
        top_triggers=top_triggers,
        weekly_insights=_build_weekly_cards(
            weekly_average,
            top_trigger,
            streak_days,
            len(weekly_entries),
        ),
    )
