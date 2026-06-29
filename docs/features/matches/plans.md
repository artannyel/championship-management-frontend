# Development Plan: Matches, Standings & Suspension Engine

This document details the step-by-step implementation phases for the Matches, Standings, and Suspensions module, covering both the Laravel backend and the Flutter frontend.

---

## 1. Backend (Laravel) Implementation Plan

### Phase 1: Domain Setup & Directories
Create the directory structure under `app/Domains/Matches/`:
- `Actions/`
- `Controllers/`
- `Database/Migrations/`
- `DTOs/`
- `Models/`
- `Repositories/`
- `Requests/`
- `Services/`

### Phase 2: Database Migrations & Models
1. Create migration `2026_06_29_300001_create_matches_table.php`. Columns: `id`, `competition_id` (FK), `home_team_id` (FK, nullable), `away_team_id` (FK, nullable), `round`, `group_name`, `stage`, `home_score`, `away_score`, `home_penalty_score`, `away_penalty_score`, `status`, `match_date`, `next_match_id` (FK, nullable), `mvp_player_id`, `home_mvp_player_id`, `away_mvp_player_id` (FKs), timestamps.
2. Create migration `2026_06_29_300002_create_match_events_table.php`. Columns: `id`, `match_id` (FK), `team_id` (FK, nullable), `user_id` (FK, nullable), `assister_id` (FK, nullable), `type` (enum), `minute`, timestamps.
3. Create migration `2026_06_29_300003_create_suspensions_table.php`. Columns: `id`, `user_id` (FK), `competition_id` (FK), `match_id` (FK), `matches_suspended`, `matches_served`, `is_active`, `reason` (enum), timestamps.
4. Implement models `Match`, `MatchEvent`, and `Suspension` under `app/Domains/Matches/Models/`. Define relations.

### Phase 3: DTOs & Validation Requests
1. Create DTOs: `MatchScoreDTO` and `MatchEventDTO`.
2. Write validation request `MatchScoreRequest` and `MatchEventRequest`.

### Phase 4: Core Domain Business Services
1. **SuspensionEngine (`app/Domains/Matches/Services/SuspensionEngine.php`)**:
   - `processMatch(Match $match)`: triggered when a match completes. Looks up match cards. Applies thresholds (3x yellow cards = 1-match ban; zeres yellow cards upon serving; direct reds = 2-match ban; double yellows = 1-match ban).
   - Handles incremental direct red suspensions for reoffending players.
   - Handles cumulative bans occurring in the same match (double yellow + direct red or yellow accumulation + double yellow).
2. **StandingAggregator (`app/Domains/Matches/Services/StandingAggregator.php`)**:
   - Aggregates wins, goals, and cards to generate division tables and Cup groups. Sequentially applies the 6 tie-breakers.
3. **BracketGenerator (`app/Domains/Matches/Services/BracketGenerator.php`)**:
   - Automatically handles repescagem math. Seeds the top direct qualifiers and pairs the remaining teams for playoff repescagem rounds to form a power-of-2 bracket.

### Phase 5: Actions, Routing & Controllers
1. Create Actions: `GenerateMatchesAction`, `LogMatchEventAction`, `UpdateMatchScoreAction`, `AssignMatchMvpAction`.
2. Create `MatchController` binding endpoints. Register routes in `routes/api.php` under v1 and auth middleware.

---

## 2. Frontend (Flutter) Implementation Plan

### Phase 1: Domain & Data Layer
1. Write entities `Match`, `MatchEvent`, and `Suspension` inside `domain/entities/`.
2. Create JSON serializable models.
3. Create `MatchRemoteDataSource` with Dio clients to request fixtures lists, submit live events, update score grids, and select MVPs.
4. Create `MatchRepositoryImpl`.

### Phase 2: State Providers
1. Build `matchDetailProvider(matchId)` AsyncNotifier to cache statistics and lineups.
2. Build `matchEventsProvider(matchId)` (StreamProvider or cache auto-refresh notifier) to fetch live event logs.

### Phase 3: Presentation UI
1. Build `MatchDetailPage` incorporating tab bars: Overview (Timeline), Statistics comparison split bars, and Lineups/MVP layout.
2. Create `TimelineEventTile` widget rendering icons and events.
3. Create comparisons progress bar.
4. Hook routes in GoRouter.
