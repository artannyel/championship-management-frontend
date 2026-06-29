# Specification: Team Management

This document defines the functional and technical specifications for managing Teams, squad rosters, access codes, player positions, and performance badges.

---

## 1. Functional Overview
- **Team Creation via Code**: An authenticated user (who becomes the Team Captain/Manager) creates a team inside a competition by providing the competition's unique `access_code`.
- **Player Enrollment via Code**: A player joins a team by providing the team's unique `team_access_code`. During enrollment, the player must select their playing position.
- **Roster Roles**: Team members can be registered as `player` (default), `coach` (manager only), or `player_coach` (playing manager).
- **Roster Badges**: Visual highlights to recognize top scorers and top assistants.
- **Suspension Flags**: Visual indicators showing players currently serving active yellow/red card match suspensions.

---

## 2. Database Schema Design (Backend)

### 2.1 Table: `teams`
Represents a team registered in a competition.
- **Fields**:
  - `id`: `BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY`
  - `competition_id`: `BIGINT UNSIGNED NOT NULL`
  - `name`: `VARCHAR(150) NOT NULL`
  - `description`: `TEXT NULL`
  - `logo_path`: `VARCHAR(255) NULL`
  - `access_code`: `VARCHAR(10) NOT NULL UNIQUE` (Used by players to join)
  - `created_at`: `TIMESTAMP NULL`
  - `updated_at`: `TIMESTAMP NULL`
- **Constraints & Foreign Keys**:
  - Foreign Key: `competition_id` references `competitions(id)` ON DELETE CASCADE.
  - Unique Constraint: `(competition_id, name)` (Prevents duplicate team names within the same competition).
- **Indexes**:
  - `teams_competition_id_foreign`: Index on `competition_id`.
  - `teams_access_code_unique`: Unique index on `access_code`.

### 2.2 Table: `team_user` (Pivot Table)
Maps users (players/coaches) to their teams.
- **Fields**:
  - `team_id`: `BIGINT UNSIGNED NOT NULL`
  - `user_id`: `BIGINT UNSIGNED NOT NULL`
  - `jersey_number`: `INT NULL`
  - `position`: `VARCHAR(50) NOT NULL` (e.g. `'goalkeeper'`, `'defender'`, `'midfielder'`, `'winger'`, `'forward'` for football; `'goalkeeper'`, `'defender'`, `'winger'`, `'pivot'` for futsal)
  - `role_in_team`: `ENUM('player', 'coach', 'player_coach') DEFAULT 'player'`
  - `is_captain`: `BOOLEAN DEFAULT FALSE`
  - `created_at`: `TIMESTAMP NULL`
  - `updated_at`: `TIMESTAMP NULL`
- **Constraints & Foreign Keys**:
  - Foreign Key: `team_id` references `teams(id)` ON DELETE CASCADE.
  - Foreign Key: `user_id` references `users(id)` ON DELETE CASCADE.
  - Primary Key: Composite `(team_id, user_id)`.

---

## 3. API Contract Specifications (REST APIs)

All API endpoints are prefixed with `/api/v1`.

### 3.1 `POST /competitions/teams`
Creates a team under a competition using the competition's access code.
- **Request Body**:
  - `competition_access_code`: `XL89Q1` (required, string, references `competitions.access_code`)
  - `name`: `Real Futsal` (required, string, max:150)
  - `description`: `Local recreational team` (optional, string)
  - `logo`: `file` (optional, image, max:2048kb)
- **Response (201 Created)**:
  ```json
  {
    "id": 1,
    "competition_id": 1,
    "name": "Real Futsal",
    "description": "Local recreational team",
    "logo_url": "https://url.com/storage/teams/logo.png",
    "access_code": "TM72Z3",
    "created_at": "2026-06-29T17:10:00.000000Z"
  }
  ```

### 3.2 `POST /teams/join`
Enrolls a player into a team using the team's access code.
- **Request Body**:
  - `team_access_code`: `TM72Z3` (required, string, references `teams.access_code`)
  - `position`: `winger` (required, string)
  - `jersey_number`: `10` (optional, integer)
  - `role_in_team`: `player` (optional, in:player,coach,player_coach)
- **Response (200 OK)**:
  ```json
  {
    "message": "Successfully joined squad",
    "team_id": 1,
    "role_in_team": "player"
  }
  ```

### 3.3 `GET /teams/{id}` (Auth Protected)
Retrieves details of a team, its roster of players, active suspensions, and individual stats.
- **Response (200 OK)**:
  ```json
  {
    "id": 1,
    "competition_id": 1,
    "name": "Real Futsal",
    "description": "...",
    "logo_url": "...",
    "access_code": "TM72Z3",
    "stats": {
      "rank": 2,
      "goal_difference": 12,
      "recent_form": ["W", "W", "D", "L"]
    },
    "roster": [
      {
        "id": 25,
        "name": "Artan Nyel",
        "jersey_number": 10,
        "position": "winger",
        "is_captain": true,
        "is_suspended": false,
        "suspension_matches": 0,
        "badges": ["team_top_scorer", "competition_top_assistant"]
      },
      {
        "id": 32,
        "name": "Alex Silva",
        "jersey_number": 1,
        "position": "goalkeeper",
        "is_captain": false,
        "is_suspended": true,
        "suspension_matches": 1,
        "suspension_reason": "3x Yellow Cards",
        "badges": []
      }
    ]
  }
  ```

---

## 4. Backend Architecture & Domain Structure

Resides in `app/Domains/Teams/`:
```
app/Domains/Teams/
├── Actions/
│   ├── CreateTeamAction.php
│   ├── UpdateTeamAction.php
│   ├── DeleteTeamAction.php
│   └── JoinTeamRosterAction.php
├── Controllers/
│   └── TeamController.php
├── Database/
│   └── Migrations/
│       ├── 2026_06_29_200001_create_teams_table.php
│       └── 2026_06_29_200002_create_team_user_table.php
├── DTOs/
│   ├── TeamDTO.php
│   └── RosterEnrollmentDTO.php
├── Models/
│   └── Team.php
├── Repositories/
│   ├── TeamRepositoryInterface.php
│   └── TeamRepository.php
└── Requests/
    ├── TeamRequest.php
    └── JoinTeamRequest.php
```

---

## 5. UI & Widget Hierarchy (Frontend)

### 5.1 `TeamDetailPage`
A visual-rich profile page for a single team.
- **Widget Hierarchy**:
  ```
  Scaffold (BackgroundColor: #121212)
  ├── CustomScrollView
  │   ├── TeamHeaderSliver (Large crest, name, manager, current standing rank, join code display)
  │   └── SliverList
  │       └── Column
  │           ├── TeamStatisticsMiniSummary (Goal diff, clean sheets, form indicators [W-W-D-L])
  │           ├── RosterSectionTitle ("Squad Roster")
  │           ├── SquadRosterListView
  │           │   └── ListView.builder (shrinkWrap: true)
  │           │       └── PlayerRosterCard (Avatar, Jersey number, Name, Position)
  │           │           └── Row (Trailing Section)
  │           │               ├── BadgeContainer (Displays Ball / Boots / Golden badges)
  │           │               └── SuspensionIndicator (If applicable, red/yellow card icon)
  │           ├── SuspensionHighlightsSectionTitle ("Suspension Alerts")
  │           └── SuspensionHighlightsListView
  │               └── ListView.builder (shrinkWrap: true)
  │                   └── SuspendedPlayerCard (Player info, red/yellow icon, reason: e.g. "3x Yellows", "Ban: 1 Match")
  ```

### 5.2 `JoinTeamBottomSheet`
Allows players to request entry into a team's roster by entering an access code.
- **Widget Hierarchy**:
  ```
  Container (Color: #1E1E1E)
  └── Padding (all: 24.0)
      └── Column (mainAxisSize: MainAxisSize.min)
          ├── Grabber
          ├── Header ("Join Squad", subtitle: "Enter the team access code provided by your captain")
          ├── Form
          │   └── TeamCodeTextFormField (icon: Icons.group, validation: 6 alphanumeric characters)
          ├── SizedBox (height: 24)
          ├── PrimaryGreenButton (text: "Send Join Request", onPressed: submitJoinTeamCode)
          └── CancelButton (onPressed: closeSheet)
  ```

---

## 6. Navigation & GoRouter Mapping
- `/teams/:id` (`TeamDetailRoute`): Displays team details, squad roster, and suspensions.
- `/championships/:championshipId/teams/new` (`CreateTeamRoute`): Create team form page.

---

## 7. State Management & Riverpod Providers
- `teamDetailProvider(String teamId)` (AsyncNotifierProviderFamily): Fetches and caches the team details, including squad, stats, and active suspensions. Invalidates on match completion or new player joining.
- `joinTeamProvider` (AutoDisposeAsyncNotifier): Submits the team code and processes status.

---

## 8. Team Roster Badges Rules
To recognize outstanding performances, badges are displayed next to player names in the squad list:

| Badge Icon | Name | Condition | Style / Color |
| :--- | :--- | :--- | :--- |
| ⚽ **Ball Icon** | Team Top Scorer | Player with the most goals logged in the team. | Silver / Team Primary Color |
| 🥾 **Boot Icon** | Team Top Assistant | Player with the most assists logged in the team. | Silver / Team Primary Color |
| 🏆 **Golden Ball** | Competition Top Scorer | Player who is the top scorer of the entire competition. | Gold Gradient |
| 🥾🏆 **Golden Boot** | Competition Top Assistant | Player who is the top assistant of the entire competition. | Gold Gradient |
| 🎖️ **Leader Badge** | Team Captain | Designated team captain. | Green Highlight |

---

## 9. Suspension Highlights Rules
A player is highlighted under "Suspension Alerts" and flagged in the squad roster if:
1. **Red Card**: Received a red card in the previous match. Results in a direct 1-match ban (indicated by a 🟥 red card badge).
2. **Yellow Card Accumulation**: Accumulated 3 yellow cards in the competition. Results in a 1-match ban (indicated by a 🟨 yellow card badge next to their name).
3. **Status Check**: Suspended players are greyed out in team match line-up selections.

---

## 10. Responsiveness Guidelines
- **Team Detail Layout**:
  - **Mobile**: Vertical sequence. Large crest header, single-column roster list, and bottom cards for suspensions.
  - **Tablet/Desktop**: Two-column split layout. Left side: crest, team description, statistics, and suspension alerts. Right side: dynamic grid of roster players (`SliverGrid` with `maxCrossAxisExtent: 220` or 2 columns) to optimize vertical screen space.
- **Access Dialogs**: The `JoinTeamBottomSheet` stretches full-width on mobile but behaves as a centered pop-up modal (`Dialog`) with a fixed width constraint (`400px`) on tablet and desktop.

