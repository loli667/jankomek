from dataclasses import dataclass
from typing import Iterable, List


@dataclass
class TherapyPracticeDTO:
    id: int
    category: str
    title: str
    description: str
    duration_minutes: int
    steps: str


THERAPY_LIBRARY: List[TherapyPracticeDTO] = [
    TherapyPracticeDTO(
        id=1,
        category="тыныс алу",
        title="4-7-8 тынысы",
        description="Тыныс алу ретін реттеп, жүйкені тыныштандыру",
        duration_minutes=5,
        steps="4 секунд дем алып, 7 секунд ұстап, 8 секундта шығарыңыз",
    ),
    TherapyPracticeDTO(
        id=2,
        category="медитация",
        title="Дене сканері",
        description="Денеңіздегі сезімдерді байқау",
        duration_minutes=7,
        steps="Басынан аяққа дейін санаңызды бағыттаңыз",
    ),
    TherapyPracticeDTO(
        id=3,
        category="өзін-өзі қабылдау",
        title="Мейірім мантрасы",
        description="Өзіңізге жылы сөздер айту",
        duration_minutes=3,
        steps="3 позитивті ой құрастырыңыз",
    ),
]


def get_all_practices() -> Iterable[TherapyPracticeDTO]:
    return THERAPY_LIBRARY


def recommend_for_mood(mood_score: int) -> Iterable[TherapyPracticeDTO]:
    if mood_score <= 2:
        return [practice for practice in THERAPY_LIBRARY if practice.category in {"тыныс алу", "өзін-өзі қабылдау"}]
    if mood_score == 3:
        return [practice for practice in THERAPY_LIBRARY if practice.category != "ұйқы"]
    return THERAPY_LIBRARY
