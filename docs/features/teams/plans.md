# Development Plan: Team Management

This document details the step-by-step implementation phases for the Team Management and squad rosters features.

---

## 1. Backend (Laravel) Implementation Plan

### Phase 1: Domain Setup & Directories
Create the directory structure under `app/Domains/Teams/`:
- `Actions/`
- `Controllers/`
- `Database/Migrations/`
- `DTOs/`
- `Models/`
- `Repositories/`
- `Requests/`

### Phase 2: Database Migrations & Models
1. Create migration `2026_06_29_200001_create_teams_table.php`. Columns: `id`, `competition_id` (foreign key), `name`, `description`, `logo_path`, `access_code` (unique, indexed), timestamps. Composite Unique Index: `(competition_id, name)`.
2. Create migration `2026_06_29_200002_create_team_user_table.php` (pivot). Columns: `team_id` (foreign key), `user_id` (foreign key), `jersey_number`, `position`, `role_in_team` (enum), `is_captain`, timestamps. Composite Primary Key: `(team_id, user_id)`.
3. Implement `Team` model in `app/Domains/Teams/Models/Team.php`. Set up relationships:
   - `belongsTo` Competition.
   - `belongsToMany` User (Roster) using `team_user` pivot with details: `jersey_number`, `position`, `role_in_team`, `is_captain`.

### Phase 3: DTOs & Validation Requests
1. Create `TeamDTO` and `RosterEnrollmentDTO`.
2. Write validation request `TeamRequest` enforcing the composite unique constraint (team name must be unique within the given `competition_id`).
3. Write validation request `JoinTeamRequest` validating the user role is `'player'` and that the player is not already enrolled in another team in the same competition.

### Phase 4: Business Logic & Actions
1. Create `CreateTeamAction`:
   - Verifies the user provides a valid competition access code.
   - Generates a unique 6-character team access code.
   - Creates the team record.
   - Attaches the creator as `coach` or `player_coach` if they join as captain.
2. Create `JoinTeamRosterAction`:
   - Verifies the team access code.
   - Registers the authenticated player inside `team_user` with their chosen position.

### Phase 5: Routing & Controllers
1. Create `TeamController` to process actions.
2. Register API endpoints in `routes/api.php` under `v1/` prefix, protected by Sanctum auth middleware.

---

## 2. Frontend (Flutter) Implementation Plan

### Phase 1: Domain & Data Layer
1. Write the `Team` entity inside `lib/src/features/teams/domain/entities/team.dart`.
2. Write the `RosterPlayer` entity inside `lib/src/features/teams/domain/entities/roster_player.dart` (containing stats, badges, and suspension details).
3. Implement JSON serializable `TeamModel` and `RosterPlayerModel`.
4. Create `TeamRemoteDataSource` calling endpoints using Dio.
5. Create `TeamRepositoryImpl`.

### Phase 2: State Providers
1. Build `teamDetailProvider(teamId)` (AsyncNotifierProviderFamily) to fetch and cache squad list.
2. Build `joinTeamProvider` to handle the status of team code submissions.

### Phase 3: Presentation UI Screens
1. Design `TeamDetailPage` featuring a sliver banner header, team statistics, roster player list with badges, and active suspensions list.
2. Create `RosterBadgeIcon` component displaying ball, boot, golden, or captain icons dynamically.
3. Build the `JoinTeamBottomSheet` slide-up panel.
4. Hook routes in GoRouter.
