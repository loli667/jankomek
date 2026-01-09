## Коллекции MongoDB и ключевые поля

### users
- `_id` (ObjectId)
- `email` (string, unique, indexed)
- `hashed_password` (string)
- `full_name` (string, optional)
- `age` (int, optional)
- `emergency_phone` (string, optional)
- `created_at` (datetime, default now)

**Индексы:**
- `email` — уникальный

### mood_entries
- `_id`
- `user_id` (ObjectId, reference to `users`)
- `mood_score` (int)
- `sentiment` (string)
- `note` (string)
- `entry_date` (date)
- `created_at` (datetime)

**Индексы:**
- `user_id`
- `user_id + entry_date`

### therapy_progress
- `_id`
- `user_id`
- `practice_id` (string)
- `started_at` (datetime)
- `completed_at` (datetime | null)
- `notes` (string | null)

**Индексы:**
- `user_id`
- `user_id + practice_id`

### chat_messages
- `_id`
- `user_id`
- `role` (user/assistant)
- `content` (string)
- `created_at`

**Индексы:**
- `user_id`

### self_checkins
- `_id`
- `user_id`
- `emotion` (string)
- `body_state` (string | null)
- `thoughts` (string | null)
- `created_at` (datetime)

**Индексы:**
- `user_id`

### resources
- `_id`
- `title`
- `author`
- `description`
- `emotion_tags` (list)
- `url`
- `cover_url`

**Индексы:**
- `emotion_tags`

### crisis_contacts
- `_id`
- `type` (hotline/support)
- `name`
- `phone`
- `description`

**Индексы:**
- `type`

### password_reset_tokens
- `_id`
- `user_id`
- `token`
- `expires_at`

**Индексы:**
- `token` (уникальный)
- TTL индекс по `expires_at`
