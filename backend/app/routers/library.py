from fastapi import APIRouter, Query

from app.schemas.resources import ResourceItemResponse
from app.services.library_service import fetch_books

router = APIRouter()


@router.get("/books", response_model=list[ResourceItemResponse])
async def get_books(
    mood: str | None = Query(default=None, description="Эмоциялық сұраныс"),
    limit: int = Query(default=10, le=20),
):
    return await fetch_books(mood, limit)
