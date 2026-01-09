CRISIS_KEYWORDS = {"self-harm", "суицид", "құтқар", "өлгім", "жарақат"}


def detect_crisis(text: str) -> bool:
    lowered = text.lower()
    return any(keyword in lowered for keyword in CRISIS_KEYWORDS)
