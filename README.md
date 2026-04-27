# BLAME!

BLAME! is a pass-and-play social party game for 3-6 players on one phone. The MVP uses Flutter so the same codebase can target iOS and Android.

The project is intentionally gameplay-first:

- Fast setup in under 30 seconds
- Secret roles shown one player at a time
- Four repeatable phases
- AI-generated story, analysis, and chaos
- Mode-based rule packs for Judge, Detective, and Chaos modes
- Offline fallback text generation for development without an API key

## Run

Flutter is not installed in this workspace right now. Once installed:

```bash
flutter pub get
flutter run
```

Optional AI integration can be wired through `lib/ai/ai_text_service.dart`. The current MVP ships with a deterministic mock engine that preserves the game flow.

## Run with Real AI

Start the backend:

```bash
cd backend
cp .env.example .env
npm install
npm run dev
```

Then run Flutter with the backend URL:

```bash
cd /Users/burakozkan/Yazılım/BLAME
/Users/burakozkan/Yazılım/flutter/bin/flutter run -d chrome --dart-define=AI_BACKEND_URL=http://localhost:8787/blame/ai
```

For iOS or Android devices, use your computer's local network IP instead of `localhost`.

## Test Distribution on Render

For test APK sharing, keep the OpenAI API key only on the backend. Do not put any API key inside Flutter or the APK.

1. Push this repository to GitHub.
2. Create a Render account and choose `Deploy for free`.
3. Create a new `Web Service` from this repository.
4. Use these settings:
   - Root Directory: `backend`
   - Build Command: `npm install`
   - Start Command: `npm start`
5. Add environment variables in Render:
   - `OPENAI_API_KEY`
   - `OPENAI_MODEL=gpt-4.1-mini`
   - `OPENAI_MODEL_DETECTIVE=gpt-4.1`
   - `CORS_ALLOWED_ORIGINS=*`
6. After deploy, verify the backend:

```bash
curl https://YOUR-SERVICE.onrender.com/health
```

You should get:

```json
{"ok":true}
```

7. Build the Android APK against the Render backend:

```bash
cd /Users/burakozkan/Yazılım/BLAME
/Users/burakozkan/Yazılım/flutter/bin/flutter build apk --release --dart-define=AI_BACKEND_URL=https://YOUR-SERVICE.onrender.com/blame/ai
```

The APK will be created at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Render free is suitable for test distribution, but it may spin down on idle and wake up slowly on the first request. For store launch or broader public use, move the backend to a paid plan.

## Docs

- [Game Design Document](docs/game_design.md)
- [Architecture](docs/architecture.md)
- [Screen Flow](docs/screen_flow.md)
- [AI Prompt Architecture](docs/ai_prompt_architecture.md)
- [Example JSON](docs/example_payloads.json)
