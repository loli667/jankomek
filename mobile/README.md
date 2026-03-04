# JanKomek Mobile

## Android Run With Local Backend

1. Start backend on your computer from the `backend` folder:

```powershell
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

2. Find your computer IPv4 address:

```powershell
ipconfig
```

3. Run Flutter on Android and pass backend URL:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.15:8000/api
```

Replace `192.168.1.15` with your real local network IP.

## Release Build

For production, deploy backend to a public `https` address and build app with:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://your-domain/api
```
