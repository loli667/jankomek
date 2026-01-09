from datetime import datetime

from pydantic import BaseModel


class ChatMessageBase(BaseModel):
    content: str


class ChatMessageResponse(ChatMessageBase):
    id: int
    role: str
    created_at: datetime

    class Config:
        from_attributes = True


class ChatRequest(BaseModel):
    message: str
    topic: str | None = None
