# BLAME AI Backend

This tiny backend lets the Flutter app use a real OpenAI model without putting the API key inside the mobile app.

## Setup

```bash
cd backend
cp .env.example .env
npm install
npm run dev
```

Set `OPENAI_API_KEY` in `.env`.

The server runs on:

```text
http://localhost:8787
```

The Flutter app should be started with:

```bash
flutter run -d chrome --dart-define=AI_BACKEND_URL=http://localhost:8787/blame/ai
```

For a physical phone, replace `localhost` with your computer's local network IP address.

## Production Shape

```text
Flutter app -> this backend -> OpenAI Responses API -> validated narrator text -> Flutter app
```

Do not put `OPENAI_API_KEY` directly in Flutter.
