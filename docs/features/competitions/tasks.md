# Tasks Checklist: Competitions Management

This checklist tracks the implementation of the Competitions, Seasons, and Divisions features on the Flutter frontend.

---

## 1. Frontend Tasks (Flutter)

### Core Code Tasks
- [ ] Create directory structure under `lib/src/features/competitions/`.
- [ ] Write entities: `Competition.dart`, `Season.dart`, `Division.dart`.
- [ ] Create data models with JSON deserializers.
- [ ] Implement `CompetitionRemoteDataSource` using Dio.
- [ ] Implement `CompetitionRepositoryImpl`.
- [ ] Build providers:
  - [ ] `competitionsDashboardProvider`
  - [ ] `seasonsListProvider`
  - [ ] `activeSeasonProvider`
  - [ ] `divisionsListProvider`
  - [ ] `standingsProvider`
  - [ ] `selectedSeasonProvider` and `selectedDivisionProvider` state caches.
  - [ ] `startNewSeasonProvider` for transition state control.

### UI Presentation Tasks
- [ ] Build `CompetitionsDashboardPage` showing stats and FABs.
- [ ] Build `SeasonSelectorDropdown` and hook it into details AppBar.
- [ ] Build `DivisionSelectorFilterRow` displaying horizontal chips.
- [ ] Build `StandingsTable` showing ranks, crests, and stats.
- [ ] Build `StartNewSeasonModal` allowing managers to Conclude and create seasons.
- [ ] Implement layout responsive adapters (Mobile tabs, Tablet/Desktop side-by-side splits, Grid layouts).
- [ ] Hook GoRouter paths in `lib/src/core/router/router.dart` and add query parameters mapping.

### Verification & Testing Tasks
- [ ] Verify UI conformance to dark layout, green Highlights, and division border indicators.
- [ ] Test layout resizing on mobile, tablet, and desktop breakpoints.
- [ ] Mock Dio endpoints and write unit tests for cache detail providers.
- [ ] Write widget tests for `SeasonSelectorDropdown` and `CompetitionDetailPage`.
- [ ] Run `flutter test`.
