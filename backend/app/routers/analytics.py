from fastapi import APIRouter, Depends

from app.core.database import get_db
from app.routers.auth import get_current_user
from app.schemas.analytics import AnalyticsSummary
from app.services.analytics_service import build_mood_summary

router = APIRouter()


@router.get("/mood", response_model=AnalyticsSummary)
async def mood_analytics(
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
):
    cursor = (
        db["mood_entries"]
        .find({"user_id": current_user["id"]})
        .sort([("entry_date", -1), ("created_at", -1)])
    )
    entries: list[dict] = []
    async for doc in cursor:
        entries.append(doc)
    return await build_mood_summary(entries, current_user)
