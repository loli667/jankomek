# Backend Deploy

## What to deploy

Deploy only the `backend` folder as a web service.

The application:

- runs FastAPI
- connects to MongoDB Atlas
- uses environment variables from the hosting platform

## Recommended first deployment

The easiest first production path is:

1. keep MongoDB Atlas as the database
2. deploy the backend to a cloud web service
3. point the Android app to the public backend URL

## Example runtime command

If your hosting platform does not use Docker, the start command is:

```bash
python -m uvicorn app.main:app --host 0.0.0.0 --port $PORT
```

Build command:

```bash
pip install -r requirements.txt
```

## Docker deploy

This folder now includes:

- `Dockerfile`
- `start.sh`
- `.dockerignore`

Any Docker-compatible platform can build and run it.

## Required environment variables

Use `.env.example` as the template.

Do not upload the real `.env` file to a public repo or image.

## Android release

Build the mobile app with the public backend URL:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://your-domain/api
```

## Important security step

Before public deployment, rotate these secrets:

- `SECRET_KEY`
- `MONGO_URI` password
- `GEMINI_API_KEY`
- `SMTP_PASSWORD`

Your production secrets should live only in the hosting platform settings, not in the repo.
