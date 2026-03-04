from fastapi import APIRouter, Depends, Query

from app.core.database import get_db
from app.routers.auth import get_current_user
from app.schemas.crisis import CrisisContactResponse, CrisisPayload

router = APIRouter()

GROUNDING_STEPS = [
    "Көзіңізбен көріп тұрған 5 нәрсені атаңыз.",
    "Денеңізбен сезіп тұрған 4 нәрсені атаңыз.",
    "Естіп тұрған 3 дыбысты атаңыз.",
    "Сезіп тұрған 2 иісті атаңыз.",
    "1 дәмді немесе ойша сезілетін дәмді атаңыз.",
]

IMMEDIATE_STEPS = [
    "Өзіңізге зиян келтіруге пайдалануға болатын заттардан алыстаңыз.",
    "Бір рет ұзақтау дем шығарып, тынысыңызды баяулатыңыз.",
    "Дәл қазір бір сенімді адамға жазыңыз немесе қоңырау шалыңыз.",
    "Егер өзіңізді қауіпсіз сезінбесеңіз, шұғыл көмекке дереу хабарласыңыз.",
]


@router.get("/", response_model=CrisisPayload)
async def crisis_data(
    country: str | None = Query(default=None),
    db=Depends(get_db),
    current_user: dict = Depends(get_current_user),
):
    query = {"country": country} if country else {}
    cursor = db["crisis_contacts"].find(query)
    contacts: list[dict] = []
    async for doc in cursor:
        contacts.append(doc)

    if not contacts:
        contacts = [
            {
                "name": "Шұғыл қолдау желісі",
                "description": "Жергілікті шұғыл және дағдарыс қолдауы",
                "phone": "111",
                "type": "hotline",
                "country": country,
            }
        ]

    contact_name = current_user.get("full_name") or "сенімді адам"
    emergency_message = (
        f"Сәлем, бұл {contact_name}. Қазір маған қиын болып тұр және жалғыз қалғым келмейді. "
        "Мүмкін болса, маған хабарласыңыз немесе жанымда болыңызшы."
    )

    return CrisisPayload(
        breathing_duration=90,
        immediate_steps=IMMEDIATE_STEPS,
        grounding_steps=GROUNDING_STEPS,
        personal_coping_steps=list(current_user.get("coping_strategies", [])),
        emergency_message_template=emergency_message,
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
