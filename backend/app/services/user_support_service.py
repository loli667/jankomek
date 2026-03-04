from datetime import datetime, timezone
from typing import Any

from app.schemas.validation import AGE_MAX, AGE_MIN

PRIVACY_VERSION = "2026-03"

FOCUS_LIBRARY = {
    "anxiety": (
        "Жүйкені тыныштандыру",
        "Реакция жасамас бұрын 3 минут тыныс алу не жерлену жаттығуын қолданып көріңіз.",
        "Қысқа тыныс алу жаттығуын ашыңыз.",
    ),
    "sleep": (
        "Кешкі қалпына келуді қорғау",
        "Кешке тыныш режим жасап, артық экран уақытын азайтыңыз.",
        "Ұйқы алдындағы 10 минуттық тыныштану рәсімін бастаңыз.",
    ),
    "stress": (
        "Жүктемені біртіндеп азайту",
        "Бір ауыр істі ең кішкентай келесі қадамға бөліп, тек соны орындаңыз.",
        "Бір қысым беріп тұрған істі және оның ең шағын қадамын жазыңыз.",
    ),
    "loneliness": (
        "Қауіпсіз байланысты күшейту",
        "Сенімді адамға қысқа хабарлама жіберіңіз немесе қандай қолдау керек екенін жазып шығыңыз.",
        "Сенімді адамға хабарласыңыз.",
    ),
    "motivation": (
        "Қарқынды жұмсақ қайтару",
        "Қарқыннан бұрын тұрақтылықты таңдаңыз. Екі минуттың өзі де прогресс.",
        "2 минуттық бастау қадамын жасаңыз.",
    ),
    "self-esteem": (
        "Өзіңізді қолдауды үйрену",
        "Өткен аптаға қарағанда жақсырақ шыққан бір нәрсені байқап, нақты атаңыз.",
        "Өзіңізге мейірімді бір сөйлем жазыңыз.",
    ),
}

GOAL_LIBRARY = {
    "feel_calmer": "Бәрін бірден шешуге емес, ең сабырлы келесі қадамды таңдауға тырысыңыз.",
    "sleep_better": "Ұйқыны төмен стимул және қайталанатын тыныш белгілер арқылы қолдаңыз.",
    "understand_triggers": "Көңіл күй қашан өзгеретінін және оған не түрткі болатынын бақылаңыз.",
    "build_routine": "Қарқыннан гөрі күнделікті шағын қайталау маңыздырақ.",
    "talk_openly": "Мінсіз сәтті күтпей, қысқа әрі шынайы белгілеу жасаңыз.",
}

CHECK_IN_TIME_COPY = {
    "morning": "Таңғы белгілеу күнге бірқалыпты реңк береді.",
    "afternoon": "Түстен кейінгі белгілеу жиналған қысымды ертерек байқауға көмектеседі.",
    "evening": "Кешкі белгілеу күнді қорытындылап, босатуға көмектеседі.",
}

TRIGGER_LABELS = {
    "work": "жұмыс",
    "study": "оқу",
    "sleep": "ұйқы",
    "family": "отбасы",
    "health": "денсаулық",
    "loneliness": "жалғыздық",
    "stress": "күйзеліс",
    "anxiety": "мазасыздық",
    "burnout": "қажу",
}


def _now_utc() -> datetime:
    return datetime.now(timezone.utc)


def _sanitize_string_list(value: Any) -> list[str]:
    if not isinstance(value, list):
        return []
    return [item.strip() for item in value if isinstance(item, str) and item.strip()]


def sanitize_age(value: Any) -> int | None:
    if isinstance(value, int) and AGE_MIN <= value <= AGE_MAX:
        return value
    return None


def sanitize_plan(value: Any) -> list[dict[str, str | int]]:
    if not isinstance(value, list):
        return []

    plan: list[dict[str, str | int]] = []
    for index, item in enumerate(value, start=1):
        if not isinstance(item, dict):
            continue

        title = item.get("title")
        description = item.get("description")
        action = item.get("action")
        day = item.get("day", index)

        if not isinstance(title, str) or not title.strip():
            continue
        if not isinstance(description, str) or not description.strip():
            continue
        if not isinstance(action, str) or not action.strip():
            continue
        if not isinstance(day, int) or not (1 <= day <= 7):
            day = index if 1 <= index <= 7 else 1

        plan.append(
            {
                "day": day,
                "title": title.strip(),
                "description": description.strip(),
                "action": action.strip(),
            }
        )

    return plan


def sanitize_check_in_time(value: Any) -> str | None:
    if value in {"morning", "afternoon", "evening"}:
        return value
    return None


def derive_support_focus(
    focus_areas: list[str] | None,
    *,
    top_trigger: str | None = None,
    average_mood: float | None = None,
) -> str:
    areas = focus_areas or []
    if top_trigger:
        trigger = TRIGGER_LABELS.get(top_trigger, top_trigger)
        return f"'{trigger}' түрткісіне назар аударып, алдын ала бір тыныштандыру қадамын дайындаңыз."
    if average_mood is not None and average_mood <= 2.5:
        return "Бүгінгі мақсатты өте шағын ұстаңыз: алдымен реттеңіз, шешімді кейін қабылдаңыз."
    if areas:
        title, description, _ = FOCUS_LIBRARY.get(
            areas[0],
            (
                "Тұрақтылықты сақтау",
                "Жұмсақ күнделікті белгілеу мен қолдаушы әдеттерді жалғастырыңыз.",
                "Бүгін бір рет белгілеу жасаңыз.",
            ),
        )
        return f"{title}: {description}"
    return "Күнделікті жұмсақ белгілеуді жалғастырып, не аз да болса көмектесетінін байқаңыз."


def build_personal_plan(
    focus_areas: list[str] | None,
    support_goals: list[str] | None,
    preferred_check_in_time: str | None,
) -> list[dict[str, str | int]]:
    areas = focus_areas or ["stress"]
    goals = support_goals or ["build_routine"]
    time_hint = CHECK_IN_TIME_COPY.get(
        preferred_check_in_time or "evening",
        CHECK_IN_TIME_COPY["evening"],
    )

    plan: list[dict[str, str | int]] = []
    for day in range(1, 8):
        area_key = areas[(day - 1) % len(areas)]
        goal_key = goals[(day - 1) % len(goals)]
        title, description, action = FOCUS_LIBRARY.get(
            area_key,
            ("Бірқалыпты қалу", "Келесі қадамды шағын әрі орындалатын етіп ұстаңыз.", "Бір жұмсақ белгілеу жасаңыз."),
        )
        goal_line = GOAL_LIBRARY.get(goal_key, "Бір шағын қолдаушы әрекетпен тұрақтылықты сақтаңыз.")
        plan.append(
            {
                "day": day,
                "title": title,
                "description": f"{description} {goal_line} {time_hint}",
                "action": action,
            }
        )
    return plan


def user_public(user_doc: dict) -> dict:
    return {
        "id": user_doc["id"],
        "email": user_doc["email"],
        "full_name": user_doc.get("full_name"),
        "age": sanitize_age(user_doc.get("age")),
        "emergency_phone": user_doc.get("emergency_phone"),
        "created_at": user_doc.get("created_at", _now_utc()),
        "onboarding_completed": bool(user_doc.get("onboarding_completed", False)),
        "focus_areas": _sanitize_string_list(user_doc.get("focus_areas")),
        "support_goals": _sanitize_string_list(user_doc.get("support_goals")),
        "preferred_check_in_time": sanitize_check_in_time(user_doc.get("preferred_check_in_time")),
        "coping_strategies": _sanitize_string_list(user_doc.get("coping_strategies")),
        "personal_plan": sanitize_plan(user_doc.get("personal_plan")),
        "privacy_version": user_doc.get("privacy_version"),
    }


def serialize_export_doc(doc: dict[str, Any]) -> dict[str, Any]:
    return {key: value for key, value in doc.items() if key != "_id"}


def build_export_payload(
    user_doc: dict,
    *,
    mood_entries: list[dict[str, Any]],
    self_checkins: list[dict[str, Any]],
    chat_messages: list[dict[str, Any]],
    therapy_progress: list[dict[str, Any]],
) -> dict[str, Any]:
    return {
        "exported_at": _now_utc(),
        "profile": user_public(user_doc),
        "mood_entries": [serialize_export_doc(item) for item in mood_entries],
        "self_checkins": [serialize_export_doc(item) for item in self_checkins],
        "chat_messages": [serialize_export_doc(item) for item in chat_messages],
        "therapy_progress": [serialize_export_doc(item) for item in therapy_progress],
    }
