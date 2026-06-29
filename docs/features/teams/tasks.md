# Tasks Checklist: Team Management

This checklist tracks the implementation of the Team and squad roster features on both the backend and frontend.

---

## 1. Backend Tasks (Laravel)

### Migration & Database Tasks
- [ ] Create `app/Domains/Teams/Database/Migrations/2026_06_29_200001_create_teams_table.php` with composite unique index.
- [ ] Create `app/Domains/Teams/Database/Migrations/2026_06_29_200002_create_team_user_table.php` pivot mapping.
- [ ] Register migrations.

### Models & Data Access Tasks
- [ ] Implement `Team` model with relationships to Competition and User.
- [ ] Implement `TeamRepositoryInterface` and Eloquent repository.
- [ ] Bind repository in the app service provider.

### DTOs & Validation Requests Tasks
- [ ] Create `TeamDTO` and `RosterEnrollmentDTO`.
- [ ] Write request validation `TeamRequest` enforcing unique team names per competition.
- [ ] Write request validation `JoinTeamRequest` validating player roles and double-enrollment restrictions.

### Actions & Business Logic Tasks
- [ ] Create `CreateTeamAction` processing competition codes and generating team access codes.
- [ ] Create `UpdateTeamAction`.
- [ ] Create `DeleteTeamAction`.
- [ ] Create `JoinTeamRosterAction` enrolling players into `team_user`.

### Controller & Routing Tasks
- [ ] Create `TeamController` with endpoints.
- [ ] Register routes under Sanctum middleware in `routes/api.php`.

### Verification & Testing Tasks
- [ ] Write feature test `tests/Feature/Teams/CreateTeamTest.php` validating unique team name constraints.
- [ ] Write feature test `tests/Feature/Teams/JoinTeamTest.php` checking player enrollment and role validations.
- [ ] Execute tests suite.

---

## 2. Frontend Tasks (Flutter)

### Core Code Tasks
- [ ] Create directory structure under `lib/src/features/teams/`.
- [ ] Write entities `Team` and `RosterPlayer`.
- [ ] Implement `TeamRemoteDataSource`.
- [ ] Implement `TeamRepositoryImpl`.
- [ ] Build providers: `teamDetailProvider` and `joinTeamProvider`.

### UI Presentation Tasks
- [ ] Build `TeamDetailPage` layout using Silver scrolling widgets.
- [ ] Build `PlayerRosterCard` widget showing jersey, name, position, and badges.
- [ ] Build `RosterBadgeIcon` component displaying ball/boot/golden/captain icons depending on player statistics.
- [ ] Build `SuspendedPlayerCard` visual alert.
- [ ] Create `JoinTeamBottomSheet` form widget.
- [ ] Hook GoRouter paths in `lib/src/core/router/router.dart`.

### Verification & Testing Tasks
- [ ] Verify UI conformance to dark layout, green highlights, and suspension flags.
- [ ] Mock Dio endpoints and write unit tests for roster providers caching logic.
- [ ] Write widget tests for `TeamDetailPage`.
- [ ] Run `flutter test`.
