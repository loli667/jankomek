from pydantic import BaseModel


class CrisisContactResponse(BaseModel):
    name: str
    description: str | None = None
    phone: str | None = None
    country: str | None = None
    type: str


class CrisisPayload(BaseModel):
    breathing_duration: int = 90
    immediate_steps: list[str]
    grounding_steps: list[str]
    personal_coping_steps: list[str]
    emergency_message_template: str
    contacts: list[CrisisContactResponse]
