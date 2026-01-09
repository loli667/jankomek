from functools import lru_cache

from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    APP_NAME: str = "JanKomek API"
    ENVIRONMENT: str = "development"
    SECRET_KEY: str
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60
    DATABASE_URL: str | None = None
    MONGO_URI: str = "mongodb://localhost:27017"
    MONGO_DB_NAME: str = "jankomek"
    GEMINI_API_KEY: str | None = None
    GEMINI_MODEL: str = "gemini-pro"
    SMTP_HOST: str | None = None
    SMTP_PORT: int | None = None
    SMTP_USERNAME: str | None = None
    SMTP_PASSWORD: str | None = None
    SMTP_FROM: str | None = None
    PASSWORD_RESET_EXP_MINUTES: int = 30

    class Config:
        env_file = ".env"


@lru_cache
def get_settings() -> Settings:
    return Settings()


settings = get_settings()
