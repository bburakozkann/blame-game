# BLAME! MVP Game Design Document

## Vision

BLAME! is a single-device social party game where 3-6 players pass one phone around, hide roles, accuse each other, write suspicions, and let a sarcastic AI stir the room. The goal is not perfect deduction. The goal is laughter, chaos, and social manipulation.

## Design Pillars

1. Social first: the strongest content comes from the players in the room.
2. Fast start: name entry, mode choice, and role reveal should take less than 30 seconds.
3. Replayable chaos: every game needs a fresh premise, new fake evidence, and changing suspicion patterns.
4. Hidden truth: the AI must never reveal the real culprit until the final reveal.
5. Mode flexibility: Judge, Detective, and Chaos modes use the same engine with different rules, roles, and win conditions.

## Visual Direction

The MVP art direction is a detective case file:

- Typewriter-style typography
- Yellowed, worn police dossier paper as the main background
- "TOP SECRET", "CLASSIFIED", "EVIDENCE", and "DECLASSIFIED" stamps
- Warm paper panels for private role and clue screens
- Red accent color for danger, verdict, and chaos states

The UI should feel like players are holding a suspicious old police file on a phone, not using a generic quiz app.

## Mobile UX Rules

- One-column layout on every screen
- Large touch targets for pass-and-play use
- Scroll-safe pages for small phones
- No separate main menu
- Player setup and mode selection happen on the first screen
- Players are added one by one with an add button

## Supported Players

- Minimum: 3
- Maximum: 6
- Device model: pass-and-play on one phone

## MVP Modes

### Judge Mode

Roles:

- 1 Judge
- 1 Culprit
- Remaining players are Innocent

Behavior:

- Judge reveals themselves socially.
- Culprit remains hidden.
- Innocents may claim innocence without proving it.
- Final can be Judge verdict or majority vote.

Win condition:

- Players win if the Culprit is selected in the final decision.
- Culprit wins if someone else is blamed.

### Detective Mode

Roles:

- 1 Detective
- 1 Culprit
- Remaining players are Witnesses

Behavior:

- Detective gets a small non-confirming hint each phase.
- AI creates ambiguity around every hint.

Win condition:

- Detective team wins if the final vote catches the Culprit.
- Culprit wins by surviving.

### Chaos Mode

Roles:

- 1 Culprit
- 1 Drama Magnet
- Remaining players are Suspects

Behavior:

- AI is more aggressive.
- Fake evidence is more absurd.
- Drama Magnet gets bonus attention but is not necessarily guilty.

Win condition:

- Culprit wins if they dodge blame.
- Group wins if they identify the Culprit.
- Drama Magnet gets a comedy badge if most accusations target them while they are innocent.

## Core Game Loop

Every game follows:

1. Add player names one by one
2. Select mode on the same screen
3. Reveal secret roles one by one
4. Phase 1
5. Phase 2
6. Phase 3
7. Phase 4
8. Final decision and AI reveal

## Phase Structure

Each of the four phases contains four steps:

1. AI story: 4-8 sentences, funny, sarcastic, manipulative, adds new suspicion without revealing truth.
2. Discussion: 3 minute visible timer, no AI speech.
3. Written input: each player names a suspect and gives a reason. Optional defense and suspicious behavior fields can be added after MVP.
4. AI analysis and chaos: AI summarizes accusations, finds contradictions, shifts suspicion, and invents fake evidence.

## Final

Players make a final decision by vote or Judge verdict, depending on mode. The AI then reveals:

- Real Culprit
- Whether the group succeeded
- Funniest bad logic
- Strongest manipulator
- Most suspicious innocent

## MVP Scope

Included:

- Local player setup
- Mode selection
- Secret role reveal
- Four phase state machine
- 3 minute timer design and implementation
- Written accusation input
- Mock AI story and analysis generator
- Final reveal

Deferred:

- Real AI backend
- Localization
- Audio assets
- Analytics
- Player profile history
- Online multiplayer
