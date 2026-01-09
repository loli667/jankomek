from datetime import date

from pydantic import BaseModel


class MoodTrendPoint(BaseModel):
    entry_date: date
    mood_score: int
    sentiment: str


class AnalyticsSummary(BaseModel):
    average_mood: float
    trend: list[MoodTrendPoint]
    ai_summary: str
