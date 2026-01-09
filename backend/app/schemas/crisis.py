from pydantic import BaseModel


class CrisisContactResponse(BaseModel):
    name: str
    description: str | None = None
    phone: str | None = None
    country: str | None = None
    type: str


class CrisisPayload(BaseModel):
    breathing_duration: int = 90
    grounding_steps: list[str]
    contacts: list[CrisisContactResponse]
