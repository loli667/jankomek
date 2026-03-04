from dataclasses import dataclass
from datetime import datetime
from typing import Iterable, List


@dataclass
class TherapyPracticeDTO:
    id: int
    category: str
    title: str
    description: str
    duration_minutes: int
    steps: str
    tags: tuple[str, ...]
    recommended_reason: str | None = None


THERAPY_LIBRARY: List[TherapyPracticeDTO] = [
    TherapyPracticeDTO(
        id=1,
        category="breathing",
        title="4-6 тыныс ырғағы",
        description="Денедегі кернеуді азайтуға арналған қысқа тыныс үлгісі.",
        duration_minutes=4,
        steps="4 секунд дем алыңыз, 6 секунд дем шығарыңыз, осыны 10 айналым қайталаңыз.",
        tags=("anxiety", "stress", "calm"),
    ),
    TherapyPracticeDTO(
        id=2,
        category="grounding",
        title="5-4-3-2-1 жерлену тәсілі",
        description="Назарды осы сәтке қайтару үшін бес сезімді қолданыңыз.",
        duration_minutes=5,
        steps="5 көріп тұрған нәрсені, 4 сезіп тұрғанды, 3 естіп тұрғанды, 2 иісті, 1 дәмді атаңыз.",
        tags=("anxiety", "stress", "overwhelm"),
    ),
    TherapyPracticeDTO(
        id=3,
        category="sleep",
        title="10 минуттық тынышталу",
        description="Денені демалысқа дайындауға көмектесетін баяу кешкі рәсім.",
        duration_minutes=10,
        steps="Жарықты бәсеңдетіңіз, жай созылыңыз, бір мазаны жазып қойыңыз, кейін экраннан алыстаңыз.",
        tags=("sleep", "stress", "evening"),
    ),
    TherapyPracticeDTO(
        id=4,
        category="self-support",
        title="Өзіңізге жанашырлық хаты",
        description="Өзіңізді сынаудың орнына, өзіңізге қолдау беретін бір хабар жазыңыз.",
        duration_minutes=6,
        steps="Не болғанын, ол қалай әсер еткенін және қазір естуіңіз керек бір мейірімді сөйлемді жазыңыз.",
        tags=("self-esteem", "motivation", "reflection"),
    ),
    TherapyPracticeDTO(
        id=5,
        category="connection",
        title="Хабарласу мәтіні",
        description="Артық түсіндірмей-ақ қолдау сұрауға көмектесетін қысқа мәтін.",
        duration_minutes=3,
        steps="Мынадай хабарлама жазыңыз: 'Бүгін маған қиын болып тұр. Қолыңыз қалса, халімді сұрап жаза аласыз ба?'",
        tags=("loneliness", "support", "connection"),
    ),
    TherapyPracticeDTO(
        id=6,
        category="focus",
        title="Екі минуттық қайта бастау",
        description="Мотивация азайғанда немесе ой шашырағанда жасалатын өте шағын қадам.",
        duration_minutes=2,
        steps="Бір істі таңдаңыз, 2 минут таймер қойыңыз және тек ең алғашқы көрініп тұрған қадамды жасаңыз.",
        tags=("motivation", "stress", "routine"),
    ),
]


def get_all_practices() -> Iterable[TherapyPracticeDTO]:
    return THERAPY_LIBRARY


def recommend_for_context(
    mood_score: int,
    *,
    focus_areas: list[str] | None = None,
    top_trigger: str | None = None,
) -> Iterable[TherapyPracticeDTO]:
    areas = set(focus_areas or [])
    if top_trigger:
        areas.add(top_trigger.lower())

    hour = datetime.now().hour
    recommendations: list[TherapyPracticeDTO] = []
    for practice in THERAPY_LIBRARY:
        score = 0
        if mood_score <= 2 and practice.category in {"breathing", "grounding", "connection"}:
            score += 3
        if mood_score == 3 and practice.category in {"self-support", "focus"}:
            score += 2
        if hour >= 20 and "evening" in practice.tags:
            score += 2
        if areas.intersection(practice.tags):
            score += 3
        if score > 0:
            recommendations.append(
                TherapyPracticeDTO(
                    **{
                        **practice.__dict__,
                        "recommended_reason": _build_reason(practice, mood_score, areas, hour),
                    }
                )
            )

    if not recommendations:
        recommendations = [
            TherapyPracticeDTO(
                **{
                    **practice.__dict__,
                    "recommended_reason": "Қарқынды жоғалтпауға арналған жұмсақ әрі қысымсыз тәжірибе.",
                }
            )
            for practice in THERAPY_LIBRARY[:3]
        ]

    recommendations.sort(
        key=lambda item: (
            0 if item.recommended_reason else 1,
            item.duration_minutes,
        )
    )
    return recommendations[:4]


def _build_reason(
    practice: TherapyPracticeDTO,
    mood_score: int,
    areas: set[str],
    hour: int,
) -> str:
    trigger_labels = {
        "work": "жұмыс",
        "study": "оқу",
        "sleep": "ұйқы",
        "family": "отбасы",
        "health": "денсаулық",
        "loneliness": "жалғыздық",
        "stress": "күйзеліс",
        "anxiety": "мазасыздық",
        "burnout": "қажу",
        "motivation": "мотивация",
        "self-esteem": "өзін бағалау",
    }
    if hour >= 20 and "evening" in practice.tags:
        return "Кешкі тынышталу уақытына жақсы сәйкес келеді."
    if areas.intersection(practice.tags):
        area = next(iter(areas.intersection(practice.tags)))
        return f"Сіздің қазіргі назарыңызға сай болғандықтан ұсынылды: {trigger_labels.get(area, area)}."
    if mood_score <= 2:
        return "Қиындау сәтке лайық қысқа әрі қолдаушы практика."
    return "Келесі жұмсақ қадам ретінде ұсынылады."
