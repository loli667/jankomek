import re
from collections.abc import Sequence

SHORT_ACKS = {"да", "ага", "угу", "ок", "okay", "yes", "нет", "no", "не знаю", "незнаю"}

GREETING_WORDS = (
    "привет",
    "здрав",
    "сәлем",
    "hello",
)
THANKS_WORDS = (
    "спасибо",
    "благодар",
    "рахмет",
    "thank",
)
ANXIETY_WORDS = (
    "трев",
    "страх",
    "паник",
    "волную",
    "беспок",
    "мазасыз",
    "қорқ",
)
SADNESS_WORDS = (
    "груст",
    "плохо",
    "тяжело",
    "одиноко",
    "устал",
    "устала",
    "без сил",
    "пусто",
    "жалғыз",
    "шарша",
)
ANGER_WORDS = (
    "злю",
    "злость",
    "бесит",
    "раздраж",
    "ненавиж",
    "ашу",
    "ашул",
)


def _normalize(text: str) -> str:
    return re.sub(r"\s+", " ", text.strip().lower())


def _contains_any(text: str, keywords: Sequence[str]) -> bool:
    return any(keyword in text for keyword in keywords)


def _latest_user_context(history: Sequence[dict[str, str]] | None) -> str | None:
    if not history:
        return None

    for item in reversed(history):
        if item.get("role") != "user":
            continue
        content = _normalize(str(item.get("content", "")))
        if content:
            return content
    return None


def _focus_snippet(message: str) -> str | None:
    snippet = re.split(r"[.!?\n]", message.strip(), maxsplit=1)[0].strip(" ,:;-")
    if not snippet:
        return None
    if len(snippet) > 90:
        snippet = snippet[:87].rstrip() + "..."
    return snippet


def _greeting_reply() -> str:
    return "Сәлем. Мен қасыңыздамын және сізбен асықпай сөйлесе аламын. Дәл қазір не болып тұр?"


def _thanks_reply() -> str:
    return "Әрқашан. Қаласаңыз, әңгімені жалғастырып, жағдайды сәл тереңірек талдай аламыз. Қазір сіз үшін ең маңыздысы не?"


def _short_ack_reply() -> str:
    return "Қазір сөз табу қиын болса, бұл қалыпты. Бір ғана сөйлемді аяқтап көріңіз: «Мені ең қатты қинайтыны...». Содан бастайық."


def _anxiety_reply(focus: str | None) -> str:
    if focus:
        return (
            f"Қазір «{focus}» тақырыбы айналасында мазасыздық көп сияқты. "
            "Бір минутқа баяулап, дем шығаруды дем алудан ұзағырақ етіп 4 рет тыныстап көріңіз. "
            "Осы жағдайда сізді ең көп не қорқытады?"
        )
    return (
        "Қазір мазасыздық көп орын алып тұрған сияқты. Алдымен денедегі кернеуді азайтып көріңіз: "
        "дем шығаруы ұзындау 4 баяу тыныс бақылауды сәл қайтаруға көмектеседі. "
        "Басыңызда ең қатты айналып тұрған ой қайсы?"
    )


def _sadness_reply(focus: str | None) -> str:
    if focus:
        return (
            f"«{focus}» тақырыбы сізге ауыр тиіп тұрғанын естіп тұрмын. "
            "Бәрін бірден шешудің қажеті жоқ: алдағы 10 минутқа бір өте кішкентай әрекет таңдаңыз, "
            "мысалы су ішу, жуыну немесе қысқа серуен. Қазір соның қайсысы қолыңыздан келеді?"
        )
    return (
        "Хабарламаңыздан қазір сізге ауыр екенін байқауға болады. Өз-өзіңізден күрт жақсаруды күтпей, "
        "алдағы 10 минутқа бір ғана шағын қадам таңдаған дұрыс. Қазір не қолыңыздан келеді?"
    )


def _anger_reply() -> str:
    return (
        "Ішіңізде көп кернеу мен ашу жиналған сияқты. Дәл қызған сәтте қақтығысты жалғастырмай, "
        "алдымен өзіңізге 2-3 минут үзіліс беріп, нақты не түрткенін атау пайдалы. Соңғы тамшы не болды?"
    )


def _advice_reply(focus: str | None) -> str:
    if focus:
        return (
            f"«{focus}» мәселесін қадам-қадаммен қарап шығайық. "
            "Қысқаша үш нәрсені жазыңыз: не болды, не сезіп тұрсыз және ең алдымен нені өзгерткіңіз келеді. "
            "Қай жерден бастаймыз?"
        )
    return (
        "Мұны асықпай талдап көрейік. Қысқаша не болғанын, не сезіп тұрғаныңызды және осы әңгімеден қандай нәтиже күтетініңізді жазыңыз. "
        "Қай бөліктен бастаймыз?"
    )


def _context_reply(focus: str | None, previous_context: str | None) -> str:
    if focus and previous_context and focus.lower() != previous_context.lower():
        return (
            f"«{focus}» тақырыбы бұған дейін айтқандарыңызбен байланысты екенін көріп тұрмын. "
            "Бәрін бірден қамтымай, бір нақты эпизодты таңдайық. "
            "Қазір ең қиыны не: ойлар ма, эмоциялар ма, әлде әрекеттер ме?"
        )

    if focus:
        return (
            f"Мен сізді естіп тұрмын. Қазір сіз үшін «{focus}» маңызды сияқты. "
            "Осыны тірек нүкте етіп алып, жағдайды асықпай қарайық. "
            "Бұл жағдайда ең ауыр сезілетіні не?"
        )

    return (
        "Мен қасыңыздамын және әңгімені жалғастыруға дайынмын. Өте қарапайым қадаммен жүре аламыз: "
        "не болғанын, не сезіп тұрғаныңызды және осы әңгімеден не күтетініңізді жазыңыз. Қазір бірінші орында не тұр?"
    )


def fallback_reply(message: str, history: Sequence[dict[str, str]] | None = None) -> str:
    normalized = _normalize(message)
    focus = _focus_snippet(message)
    previous_context = _latest_user_context(history)

    if not normalized:
        return "Мен осындамын. Дәл қазір не болып жатқанын екі-үш сөзбен жаза аласыз."
    if normalized in SHORT_ACKS:
        return _short_ack_reply()
    if _contains_any(normalized, GREETING_WORDS):
        return _greeting_reply()
    if _contains_any(normalized, THANKS_WORDS):
        return _thanks_reply()
    if _contains_any(normalized, ANXIETY_WORDS):
        return _anxiety_reply(focus)
    if _contains_any(normalized, SADNESS_WORDS):
        return _sadness_reply(focus)
    if _contains_any(normalized, ANGER_WORDS):
        return _anger_reply()
    if "?" in message or "что делать" in normalized or "как" in normalized:
        return _advice_reply(focus)
    return _context_reply(focus, previous_context)
