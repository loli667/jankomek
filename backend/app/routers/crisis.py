from fastapi import APIRouter, Depends, Query

from app.core.database import get_db
from app.schemas.crisis import CrisisContactResponse, CrisisPayload

router = APIRouter()

GROUNDING_STEPS = [
    "5 зат: айналаңыздағы 5 затты атаңыз",
    "4 дыбыс: естіп тұрған 4 дыбысты байқаңыз",
    "3 сезім: денеңіздегі 3 сезімді сипаттаңыз",
    "2 иіс: сезіп тұрған 2 иісті атаңыз",
    "1 дәм: аузыңыздағы немесе есіңіздегі 1 дәмді айтыңыз",
]


@router.get("/", response_model=CrisisPayload)
async def crisis_data(
    country: str | None = Query(default=None),
    db=Depends(get_db),
):
    query = {"country": country} if country else {}
    cursor = db["crisis_contacts"].find(query)
    contacts: list[dict] = []
    async for doc in cursor:
        contacts.append(doc)

    if not contacts:
        contacts = [
            {
                "name": "SOS Қазақстан",
                "description": "Баспана және қолдау",
                "phone": "150",
                "type": "hotline",
                "country": country,
            }
        ]

    return CrisisPayload(
        breathing_duration=90,
        grounding_steps=GROUNDING_STEPS,
        contacts=[
            CrisisContactResponse(
                name=contact.get("name"),
                description=contact.get("description"),
                phone=contact.get("phone"),
                country=contact.get("country"),
                type=contact.get("type"),
            )
            for contact in contacts
        ],
    )
