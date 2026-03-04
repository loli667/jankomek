POSITIVE_WORDS = {"қуанышты", "рахмет", "керемет", "жақсы", "жеңіл"}
NEGATIVE_WORDS = {"мұң", "қиын", "мазасыз", "жаман", "қатты", "ауыр"}


def analyze_sentiment(text: str | None) -> str:
    if not text:
        return "neutral"

    lowered = text.lower()
    score = 0
    score += sum(word in lowered for word in POSITIVE_WORDS)
    score -= sum(word in lowered for word in NEGATIVE_WORDS)

    if score > 0:
        return "positive"
    if score < 0:
        return "negative"
    return "neutral"
