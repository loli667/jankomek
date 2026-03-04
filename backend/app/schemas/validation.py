import re

from pydantic import ValidationInfo

PASSWORD_MIN_LENGTH = 8
PASSWORD_MAX_LENGTH = 128
FULL_NAME_MIN_LENGTH = 2
FULL_NAME_MAX_LENGTH = 100
AGE_MIN = 12
AGE_MAX = 120

_UPPERCASE_RE = re.compile(r"[A-Z]")
_LOWERCASE_RE = re.compile(r"[a-z]")
_DIGIT_RE = re.compile(r"\d")
_SPECIAL_RE = re.compile(r"[^A-Za-z0-9]")
_PHONE_ALLOWED_RE = re.compile(r"^\+?[0-9()\-\s]{10,20}$")


def normalize_email(value: str) -> str:
    return value.strip().lower()


def normalize_optional_text(value: str | None) -> str | None:
    if value is None:
        return None
    normalized = " ".join(value.strip().split())
    return normalized or None


def normalize_string_list(
    value: list[str] | tuple[str, ...] | None,
    *,
    field_label: str,
    max_items: int,
    max_length: int,
    min_items: int = 0,
) -> list[str]:
    items = value or []
    normalized: list[str] = []

    for item in items:
        cleaned = normalize_optional_text(item)
        if cleaned and cleaned not in normalized:
            if len(cleaned) > max_length:
                raise ValueError(f"{field_label} элементтері {max_length} таңбадан аспауы керек")
            normalized.append(cleaned)

    if len(normalized) < min_items:
        raise ValueError(f"{field_label} кемінде {min_items} элементтен тұруы керек")
    if len(normalized) > max_items:
        raise ValueError(f"{field_label} ең көбі {max_items} элементтен тұруы керек")

    return normalized


def normalize_phone(value: str | None) -> str | None:
    if value is None:
        return None

    normalized = value.strip()
    if not normalized:
        return None

    if not _PHONE_ALLOWED_RE.fullmatch(normalized):
        raise ValueError("Жедел байланыс нөмірінде 10-15 сан болуы керек")

    digits = re.sub(r"\D", "", normalized)
    if not 10 <= len(digits) <= 15:
        raise ValueError("Жедел байланыс нөмірінде 10-15 сан болуы керек")

    return f"+{digits}" if normalized.startswith("+") else digits


def validate_full_name(value: str | None, *, required: bool) -> str | None:
    normalized = normalize_optional_text(value)
    if normalized is None:
        if required:
            raise ValueError("Аты-жөні міндетті")
        return None

    if len(normalized) < FULL_NAME_MIN_LENGTH:
        raise ValueError("Аты-жөні кемінде 2 таңбадан тұруы керек")
    if len(normalized) > FULL_NAME_MAX_LENGTH:
        raise ValueError("Аты-жөні 100 таңбадан аспауы керек")
    return normalized


def validate_age(value: int | None) -> int | None:
    if value is None:
        return None
    if not AGE_MIN <= value <= AGE_MAX:
        raise ValueError("Жас 12 мен 120 аралығында болуы керек")
    return value


def validate_password_rules(value: str, *, field_label: str) -> str:
    if not value:
        raise ValueError(f"{field_label} міндетті")
    if value != value.strip():
        raise ValueError(f"{field_label} басында не соңында бос орын болмауы керек")
    if len(value) < PASSWORD_MIN_LENGTH:
        raise ValueError(f"{field_label} кемінде 8 таңбадан тұруы керек")
    if len(value) > PASSWORD_MAX_LENGTH:
        raise ValueError(f"{field_label} 128 таңбадан аспауы керек")
    if not _UPPERCASE_RE.search(value):
        raise ValueError(f"{field_label} кемінде бір бас әріптен тұруы керек")
    if not _LOWERCASE_RE.search(value):
        raise ValueError(f"{field_label} кемінде бір кіші әріптен тұруы керек")
    if not _DIGIT_RE.search(value):
        raise ValueError(f"{field_label} кемінде бір саннан тұруы керек")
    if not _SPECIAL_RE.search(value):
        raise ValueError(f"{field_label} кемінде бір арнайы таңбадан тұруы керек")
    return value


def validate_login_password(value: str) -> str:
    if not value:
        raise ValueError("Құпиясөз міндетті")
    if len(value) > PASSWORD_MAX_LENGTH:
        raise ValueError("Құпиясөз 128 таңбадан аспауы керек")
    return value


def same_passwords_forbidden(new_password: str, info: ValidationInfo) -> str:
    current_password = info.data.get("current_password")
    if current_password and current_password == new_password:
        raise ValueError("Жаңа құпиясөз қазіргі құпиясөзден бөлек болуы керек")
    return new_password
