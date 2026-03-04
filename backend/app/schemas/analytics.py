from datetime import date

from pydantic import BaseModel


class MoodTrendPoint(BaseModel):
    entry_date: date
    mood_score: float
    sentiment: str


class TriggerInsight(BaseModel):
    name: str
    count: int


class WeeklyInsightCard(BaseModel):
    title: str
    description: str
    tone: str


class AnalyticsSummary(BaseModel):
    average_mood: float
    weekly_average: float
    entries_count: int
    streak_days: int
    trend: list[MoodTrendPoint]
    ai_summary: str
    suggested_focus: str
    top_triggers: list[TriggerInsight]
    weekly_insights: list[WeeklyInsightCard]
