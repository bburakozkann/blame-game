# BLAME! MVP Architecture

## Technology

Chosen stack: Flutter.

Reason:

- Single codebase for iOS and Android
- Fast UI iteration
- Strong enough local state tooling for MVP
- Easy later integration with native haptics, audio, and subscriptions

## Module Layout

```text
lib/
  ai/          AI prompt building and text service abstraction
  core/        Game controller, state machine, timer
  data/        Seed data and serialization helpers
  modes/       Mode definitions, role rules, win conditions
  ui/          Screens, widgets, app shell
```

## Data Model

### Player

- id
- name
- role
- hasSeenRole
- scoreTags

### Role

- id
- title
- publicHint
- secretInstruction
- isCulprit
- isAuthority

### GameSession

- id
- mode
- players
- culpritPlayerId
- currentPhaseIndex
- currentStep
- phaseRecords
- finalDecision
- status

### PhaseRecord

- phaseNumber
- aiStory
- discussionStartedAt
- discussionDurationSeconds
- playerInputs
- aiAnalysis

### PlayerInput

- playerId
- accusedPlayerId
- reason
- defense
- suspiciousBehavior

## State Machine

States:

```text
setupPlayers
modeSelection
roleRevealIntro
roleRevealPrivate
phaseStory
discussion
writtenInput
aiAnalysis
finalDecision
finalReveal
finished
```

Transitions:

```text
setupPlayers -> modeSelection
modeSelection -> roleRevealIntro
roleRevealIntro -> roleRevealPrivate
roleRevealPrivate -> phaseStory
phaseStory -> discussion
discussion -> writtenInput
writtenInput -> aiAnalysis
aiAnalysis -> phaseStory or finalDecision
finalDecision -> finalReveal
finalReveal -> finished
```

## Mode-Based System

Each game mode implements:

- role distribution
- phase prompt modifiers
- AI personality intensity
- final decision type
- win condition

This keeps the engine stable while allowing new modes without rewriting screens.

## Timer System

The timer is owned by `DiscussionTimer` and controlled by `GameController`.

Rules:

- Default duration: 180 seconds
- Ticks every second
- Emits remaining seconds
- On zero, stops itself and unlocks continue
- UI can trigger sound and vibration hooks

MVP uses a visual warning. Native haptics/audio can be added through Flutter plugins:

- `vibration`
- `audioplayers`

## AI Integration Plan

The app depends on `AiTextService`, not a specific provider.

Implementations:

- `MockAiTextService`: local MVP, no network required
- `RemoteBackendAiTextService`: calls backend endpoint, never directly exposes API keys from the app
- `FallbackAiTextService`: uses real AI first, then falls back to mock text if the backend is unavailable

Recommended production flow:

```text
Flutter app -> secure backend -> OpenAI API -> backend validation -> Flutter app
```

The backend should enforce:

- never reveal culprit before final
- 4-8 sentence phase story length
- safe party-game tone
- no harassment or protected-class targeting
- output JSON schema

## Real AI Engine

Yes, BLAME! can use OpenAI models for the narrator. The mobile app should not call OpenAI directly with a secret API key. Use a small backend endpoint instead:

```text
Flutter RemoteBackendAiTextService
  -> POST /blame/ai
  -> backend calls OpenAI Responses API
  -> backend validates "do not reveal culprit"
  -> returns narrator text
```

The Flutter code already has `AiTextService` as an interface. Pass `--dart-define=AI_BACKEND_URL=...` to use `RemoteBackendAiTextService`; leave it empty to use `MockAiTextService`.
