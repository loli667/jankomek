from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.config import settings
from app.core.database import close_mongo_client, get_database
from app.routers import analytics, auth, chat, crisis, mood, therapy, users, self_checkin, library


@asynccontextmanager
async def lifespan(_: FastAPI):
    db = get_database()
    await db["users"].create_index("email", unique=True)

    await db["mood_entries"].create_index([("user_id", 1), ("entry_date", -1)])
    await db["chat_messages"].create_index([("user_id", 1), ("created_at", -1)])
    await db["self_checkins"].create_index([("user_id", 1), ("created_at", -1)])
    await db["therapy_progress"].create_index([("user_id", 1), ("therapy_id", 1)], unique=True)

    await db["password_reset_tokens"].create_index("token", unique=True)
    await db["password_reset_tokens"].create_index("expires_at", expireAfterSeconds=0)
    await db["password_reset_tokens"].create_index("user_id")
    await db["crisis_contacts"].create_index("country")

    try:
        yield
    finally:
        close_mongo_client()


app = FastAPI(title=settings.APP_NAME, version="0.1.0", lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
app.include_router(auth.router, prefix="/api/auth", tags=["auth"])
app.include_router(users.router, prefix="/api/users", tags=["users"])
app.include_router(mood.router, prefix="/api/mood", tags=["mood"])
app.include_router(therapy.router, prefix="/api/therapy", tags=["therapy"])
app.include_router(chat.router, prefix="/api/chat", tags=["chat"])
app.include_router(self_checkin.router, prefix="/api/self-checkin", tags=["self-checkin"])
app.include_router(library.router, prefix="/api/library", tags=["library"])
app.include_router(crisis.router, prefix="/api/crisis", tags=["crisis"])
app.include_router(analytics.router, prefix="/api/analytics", tags=["analytics"])


@app.get("/health", tags=["health"])
def read_health() -> dict[str, str]:
    return {"status": "ok"}
