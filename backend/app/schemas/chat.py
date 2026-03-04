from datetime import datetime

from pydantic import BaseModel, Field


class ChatSupportAction(BaseModel):
    label: str
    kind: str
    payload: str | None = None


class ChatMessageBase(BaseModel):
    content: str


class ChatMessageResponse(ChatMessageBase):
    id: int
    role: str
    created_at: datetime
    detected_crisis: bool = False
    support_actions: list[ChatSupportAction] = Field(default_factory=list)

    class Config:
        from_attributes = True


class ChatRequest(BaseModel):
    message: str
    topic: str | None = None
