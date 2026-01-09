from datetime import datetime

FALLBACK_RESPONSES = [
    "Мен сізді тыңдап тұрмын. Қазір не сезініп тұрсыз?",
    "Өзіңізге мейіріммен қараңыз. Қандай шағын әрекет көмектесуі мүмкін?",
    "Бүгінгі күніңізді жақсартатын бір нәрсе ойыңызға келе ме?",
]


def fallback_reply(message: str) -> str:
    index = (len(message) + int(datetime.utcnow().timestamp())) % len(FALLBACK_RESPONSES)
    return FALLBACK_RESPONSES[index]
