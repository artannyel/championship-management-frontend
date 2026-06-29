# Tasks Checklist: Matches, Standings & Suspensions

This checklist tracks the implementation of the Match management, event logging, standings aggregation, and suspension engine on both the backend and frontend.

---

## 1. Backend Tasks (Laravel)

### Migration & Database Tasks
- [ ] Create `app/Domains/Matches/Database/Migrations/2026_06_29_300001_create_matches_table.php` (including self-referencing bracket pointers).
- [ ] Create `app/Domains/Matches/Database/Migrations/2026_06_29_300002_create_match_events_table.php`.
- [ ] Create `app/Domains/Matches/Database/Migrations/2026_06_29_300003_create_suspensions_table.php`.
- [ ] Register migrations.

### Models & Data Access Tasks
- [ ] Implement `Match`, `MatchEvent`, and `Suspension` models under `app/Domains/Matches/Models/`.
- [ ] Implement repositories: `MatchRepository` and `SuspensionRepository`. Bind them in service provider.

### DTOs & Validation Requests Tasks
- [ ] Create `MatchScoreDTO` and `MatchEventDTO`.
- [ ] Write request validation rules: `MatchScoreRequest` and `MatchEventRequest`.

### Business Logic Services Tasks
- [ ] Implement `SuspensionEngine.php`:
  - [ ] Write card accumulation check logic (3x yellows = 1 match).
  - [ ] Write logic to reset card counts upon serving a suspension.
  - [ ] Write logic for double yellow bans and direct red bans.
  - [ ] Write incremental penalty logic for reoffending direct red cards.
  - [ ] Implement cumulative bans calculation (e.g. Case A: yellow threshold + double yellow, Case B: yellow threshold + direct red).
- [ ] Implement `StandingAggregator.php` using the sequential 6 tie-breakers.
- [ ] Implement `BracketGenerator.php` with Cup playoff repescagem math.

### Actions Tasks
- [ ] Implement `GenerateMatchesAction.php`.
- [ ] Implement `UpdateMatchScoreAction.php` (triggering SuspensionEngine and standings on complete).
- [ ] Implement `LogMatchEventAction.php`.
- [ ] Implement `AssignMatchMvpAction.php`.

### Controller & Routing Tasks
- [ ] Create `MatchController` with endpoints.
- [ ] Register routes under Sanctum middleware in `routes/api.php`.

### Verification & Testing Tasks
- [ ] Write comprehensive unit tests for `SuspensionEngine` covering yellow resets, reoffending reds, and cumulative cases (Case A and B).
- [ ] Write feature test `tests/Feature/Matches/UpdateScoreTest.php` verifying standings calculation and tournament bracket updates.
- [ ] Execute tests suite.

---

## 2. Frontend Tasks (Flutter)

### Core Code Tasks
- [ ] Create feature folder layout under `lib/src/features/matches/`.
- [ ] Write entities `Match`, `MatchEvent`, and `Suspension`.
- [ ] Implement `MatchRemoteDataSource` using Dio.
- [ ] Implement `MatchRepositoryImpl`.
- [ ] Build providers: `matchDetailProvider` and `matchEventsProvider`.

### UI Presentation Tasks
- [ ] Build `MatchDetailPage` layout with Slivers and Scoreboard banner card.
- [ ] Build `MatchTimelineWidget` displaying chronological event icons (goals, cards, substitutions).
- [ ] Build Comparison Stats Chart components.
- [ ] Build `MatchMvpCard` and Lineup lists widget.
- [ ] Hook GoRouter paths in `lib/src/core/router/router.dart`.

### Verification & Testing Tasks
- [ ] Verify UI conformance to dark layout, green highlights, timeline connectors, and scoreboard animations.
- [ ] Mock Dio endpoints and write unit tests for providers caching.
- [ ] Write widget tests for `MatchDetailPage`.
- [ ] Run `flutter test`.
