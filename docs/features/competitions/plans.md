# Development Plan: Competitions Management

This document details the step-by-step implementation phases for the Competitions, Seasons, and Divisions features on the Flutter frontend.

---

## 1. Frontend (Flutter) Implementation Steps

### Phase 1: Domain & Data Layer
1. Write entities:
   - `Competition` inside `lib/src/features/competitions/domain/entities/competition.dart`.
   - `Season` inside `lib/src/features/competitions/domain/entities/season.dart`.
   - `Division` inside `lib/src/features/competitions/domain/entities/division.dart`.
2. Implement JSON serializable Models: `CompetitionModel`, `SeasonModel`, `DivisionModel`.
3. Implement `CompetitionRemoteDataSource` using Dio to call:
   - `getCompetitions()`
   - `getSeasons(competitionId)`
   - `getDivisions(seasonId)`
   - `getStandings(divisionId)`
   - `startNextSeason(competitionId, seasonName)`
   - `joinCompetition(accessCode)`
4. Implement `CompetitionRepositoryImpl`.

### Phase 2: State Providers
1. Build `competitionsDashboardProvider` (AsyncNotifier) to fetch active listings.
2. Build `seasonsListProvider(competitionId)` to fetch historical seasons.
3. Build `activeSeasonProvider(competitionId)` to resolve the active season.
4. Build `selectedSeasonProvider` (StateProvider) to manage the currently selected season in the dropdown.
5. Build `divisionsListProvider(seasonId)` to cache divisions list.
6. Build `selectedDivisionProvider` (StateProvider) to cache the selected division chip.
7. Build `standingsProvider(divisionId)` to load tables.

### Phase 3: Presentation UI Screens
1. Create `CompetitionsDashboardPage` displaying stats and actions buttons.
2. Create `CompetitionDetailPage` structuring:
   - AppBar containing the Season selector dropdown.
   - TabBar layout.
   - `RankingTabView` rendering the horizontal scrolling chips for `DivisionSelectorFilterRow` and the `StandingsTable`.
   - `StartNewSeasonModal` to prompt managers for new seasons input.
3. Implement responsive layouts (Grid columns count on tablet/desktop, split-screen ranking vs round fixtures on larger screens).
4. Hook routes in GoRouter.
