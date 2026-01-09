from pydantic import BaseModel, HttpUrl


class ResourceQuery(BaseModel):
    category: str | None = None
    mood: str | None = None
    limit: int = 10


class ResourceItemResponse(BaseModel):
    title: str
    author: str | None = None
    description: str | None = None
    url: HttpUrl
    cover_url: HttpUrl | None = None
    category: str
    emotion_tags: list[str] = []
