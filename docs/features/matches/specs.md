# Specification: Matches, Standings & Suspension Engine

This document defines the functional and technical specifications for the Matches module, containing match scheduling, live game logging, League standing aggregation, Cup bracket generations, and the complex, stateful Suspension Accumulation Engine.

---

## 1. Functional Overview
- **Match Lifecycle**: Matches transition through states: `scheduled` (upcoming) -> `ongoing` (live score) -> `completed` (finished).
- **Admins & Assistants Roles**: Only competition managers and designated helper/assistant accounts are authorized to update match scores and log match events.
- **Match Events Logging**: During a match, authorized users can record goals (and associated assists), own goals, yellow cards, and red cards (direct or double yellow).
  - *Note on Own Goals*: Own goals do not count towards the player's total goal stats for top scorer, and do not support assists.
- **Suspension Engine**: Calculates active player bans dynamically upon match completion.
- **MVP Selection**: After completion, the manager can optionally select the match MVP (Man of the Match) and team MVPs. Selecting the match MVP automatically marks them as their team MVP.
- **Fixtures Navigation**: Allows browsing through round fixtures and knockout phases.

---

## 2. Database Schema Design (Backend)

### 2.1 Table: `matches`
Represents a match fixture.
- **Fields**:
  - `id`: `BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY`
  - `competition_id`: `BIGINT UNSIGNED NOT NULL`
  - `home_team_id`: `BIGINT UNSIGNED NULL` (Can be null before knockout seeds are drawn)
  - `away_team_id`: `BIGINT UNSIGNED NULL`
  - `round`: `INT NULL` (League round or Cup group stage round)
  - `group_name`: `VARCHAR(10) NULL` (Group A, B, etc., if group stage)
  - `stage`: `VARCHAR(50) NOT NULL` (e.g. `'league'`, `'group_stage'`, `'repescagem'`, `'round_of_16'`, `'quarterfinals'`, `'semifinals'`, `'final'`)
  - `home_score`: `INT DEFAULT 0`
  - `away_score`: `INT DEFAULT 0`
  - `home_penalty_score`: `INT NULL`
  - `away_penalty_score`: `INT NULL`
  - `status`: `ENUM('scheduled', 'ongoing', 'completed') DEFAULT 'scheduled'`
  - `match_date`: `DATETIME NOT NULL`
  - `next_match_id`: `BIGINT UNSIGNED NULL` (Self-referencing FK to seed the next bracket stage)
  - `mvp_player_id`: `BIGINT UNSIGNED NULL` (Match MVP)
  - `home_mvp_player_id`: `BIGINT UNSIGNED NULL` (Home team MVP)
  - `away_mvp_player_id`: `BIGINT UNSIGNED NULL` (Away team MVP)
  - `created_at`: `TIMESTAMP NULL`
  - `updated_at`: `TIMESTAMP NULL`
- **Constraints**:
  - Foreign Key: `competition_id` references `competitions(id)` ON DELETE CASCADE.
  - Foreign Key: `home_team_id` references `teams(id)` ON DELETE SET NULL.
  - Foreign Key: `away_team_id` references `teams(id)` ON DELETE SET NULL.
  - Foreign Key: `next_match_id` references `matches(id)` ON DELETE SET NULL.
  - Foreign Keys: `mvp_player_id`, `home_mvp_player_id`, `away_mvp_player_id` reference `users(id)` ON DELETE SET NULL.

### 2.2 Table: `match_events`
Logs real-time events that occur during a match.
- **Fields**:
  - `id`: `BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY`
  - `match_id`: `BIGINT UNSIGNED NOT NULL`
  - `team_id`: `BIGINT UNSIGNED NULL` (Team that benefited/conceded)
  - `user_id`: `BIGINT UNSIGNED NULL` (Player who triggered the event)
  - `assister_id`: `BIGINT UNSIGNED NULL` (Player who assisted the goal - only applicable for goals)
  - `type`: `ENUM('goal', 'own_goal', 'yellow_card', 'red_card', 'double_yellow_red') NOT NULL`
  - `minute`: `INT NOT NULL`
  - `created_at`: `TIMESTAMP NULL`
  - `updated_at`: `TIMESTAMP NULL`
- **Constraints**:
  - Foreign Key: `match_id` references `matches(id)` ON DELETE CASCADE.
  - Foreign Key: `team_id` references `teams(id)` ON DELETE CASCADE.
  - Foreign Key: `user_id` references `users(id)` ON DELETE SET NULL.
  - Foreign Key: `assister_id` references `users(id)` ON DELETE SET NULL.

### 2.3 Table: `suspensions`
Tracks active and served bans for players.
- **Fields**:
  - `id`: `BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY`
  - `user_id`: `BIGINT UNSIGNED NOT NULL`
  - `competition_id`: `BIGINT UNSIGNED NOT NULL`
  - `match_id`: `BIGINT UNSIGNED NOT NULL` (Match where the suspension was incurred)
  - `matches_suspended`: `INT NOT NULL` (Total number of matches banned)
  - `matches_served`: `INT DEFAULT 0` (Matches already sat out)
  - `is_active`: `BOOLEAN DEFAULT TRUE`
  - `reason`: `ENUM('yellow_accumulation', 'double_yellow', 'direct_red') NOT NULL`
  - `created_at`: `TIMESTAMP NULL`
  - `updated_at`: `TIMESTAMP NULL`

---

## 3. Structural Rules & Business Logic

### 3.1 Suspension Accumulation Engine
Bans are calculated on match completion (`status` transitions to `completed`) and are cumulative:

1. **Yellow Card Accumulation**:
   - Every **3 yellow cards** in the same competition yields a **1-match suspension**.
   - Upon serving the suspension, the accumulated card count resets to 0.
2. **Direct Red Card**:
   - Results in a base suspension of **2 matches** (or configuration value `direct_red_suspension_matches`).
3. **Double Yellow (Red by 2 Yellows in a single match)**:
   - Results in a **1-match suspension** (or configuration value `double_yellow_suspension_matches`).
4. **Reoffending Direct Red Penalty**:
   - If a player receives a second or subsequent direct red card in the same competition, they receive the base suspension plus `reoffending_red_increment` matches.
   - Formula: $\text{Suspension Matches} = \text{Base} + (\text{Red Card Occurrences} - 1) \times \text{Increment}$.
5. **Cumulative Calculations Cases**:
   - **Case A**: A player has 2 yellow cards. In the match, they get a yellow card. This triggers a 1-match suspension (accumulation threshold hit) and their yellow card count resets to 0. Later in the same match, they get a second yellow card, receiving a red. This double yellow adds a 1-match suspension. **Total suspension = 2 matches**, and the player begins the next active match with a balance of 1 yellow card.
   - **Case B**: A player has 2 yellow cards. They get a yellow card in the match (triggering 1-match suspension and reset). Later in the same match, they receive a direct red card (adding a 2-match suspension). **Total suspension = 3 matches**, and their yellow card balance starts at 0.

---

### 3.2 League Standings Aggregator
Rankings are evaluated using the sequential criteria priority:
1. **Wins**: Higher count ranks higher.
2. **Goal Difference (GD)**: Total Goals minus Total Conceded.
3. **Goals Scored (GS)**.
4. **Least Direct Reds**.
5. **Least Yellows**.
6. **Head-to-Head**: Points and goal difference in matches between tied teams.

---

### 3.3 Cup Repescagem Bracket Math
To resolve qualified teams $Q$ into a perfect power of 2 ($P$):
- $P = 2^{\lfloor \log_2(Q) \rfloor}$ (e.g. if $Q = 12$, $P = 8$).
- Repescagem matches to run: $M = Q - P$.
- Teams in repescagem: $2M = 2(Q - P)$.
- Direct qualifiers (top seeds): $2P - Q$.
- Playoff seeding: Seed $2P - Q + 1$ plays Seed $Q$, Seed $2P - Q + 2$ plays Seed $Q - 1$, etc.

---

## 4. API Contract Specifications (REST APIs)

All API endpoints are prefixed with `/api/v1`.

### 4.1 `GET /competitions/{id}/fixtures`
Lists fixtures grouped by rounds/stages.
- **Response (200 OK)**:
  ```json
  [
    {
      "round": 1,
      "stage": "league",
      "matches": [
        {
          "id": 10,
          "home_team": { "id": 1, "name": "Real Futsal", "logo_url": "..." },
          "away_team": { "id": 2, "name": "Inter Club", "logo_url": "..." },
          "home_score": 3,
          "away_score": 1,
          "status": "completed",
          "match_date": "2026-06-29T19:00:00Z"
        }
      ]
    }
  ]
  ```

### 4.2 `POST /matches/{id}/events` (Auth Protected)
Logs a event during a match.
- **Request Body**:
  ```json
  {
    "team_id": 1,
    "user_id": 25,
    "assister_id": 14,
    "type": "goal",
    "minute": 12
  }
  ```
- **Response (201 Created)**: Returns the logged match event details.

### 4.3 `PUT /matches/{id}/score` (Auth Protected)
Closes the match and saves the final score. Triggers the Standings Aggregator and the Suspension Engine.
- **Request Body**:
  ```json
  {
    "home_score": 3,
    "away_score": 1,
    "home_penalty_score": null,
    "away_penalty_score": null
  }
  ```
- **Response (200 OK)**: Returns updated match status.

### 4.4 `POST /matches/{id}/mvp` (Auth Protected)
Optionally defines match and team MVPs.
- **Request Body**:
  ```json
  {
    "mvp_player_id": 25,
    "home_mvp_player_id": 25,
    "away_mvp_player_id": 30
  }
  ```
- **Response (200 OK)**: Returns MVPs confirmation.

---

## 5. Backend Architecture & Domain Structure

Resides in `app/Domains/Matches/`:
```
app/Domains/Matches/
├── Actions/
│   ├── GenerateMatchesAction.php
│   ├── LogMatchEventAction.php
│   ├── UpdateMatchScoreAction.php
│   └── AssignMatchMvpAction.php
├── Controllers/
│   └── MatchController.php
├── Database/
│   └── Migrations/
│       ├── 2026_06_29_300001_create_matches_table.php
│       ├── 2026_06_29_300002_create_match_events_table.php
│       └── 2026_06_29_300003_create_suspensions_table.php
├── DTOs/
│   ├── MatchScoreDTO.php
│   └── MatchEventDTO.php
├── Models/
│   ├── Match.php
│   ├── MatchEvent.php
│   └── Suspension.php
├── Repositories/
│   ├── MatchRepositoryInterface.php
│   └── MatchRepository.php
├── Requests/
│   ├── MatchScoreRequest.php
│   └── MatchEventRequest.php
└── Services/
    ├── SuspensionEngine.php
    ├── StandingAggregator.php
    └── BracketGenerator.php
```

---

## 6. UI & Widget Hierarchy (Frontend)

### 6.1 `MatchDetailPage`
A details screen representing a completed, live, or upcoming match.
- **Widget Hierarchy**:
  ```
  Scaffold (BackgroundColor: #121212)
  ├── MatchAppBar (BackButton, ShareIcon, CompetitionNameText)
  └── CustomScrollView
      ├── MatchHeaderSliver (Home Crest, Away Crest, Scoreboard, Status [Live, FT, HT, Scheduled])
      └── SliverList
          └── Column
              ├── TabBar (Overview, Statistics, Lineups)
              └── TabBarView
                  ├── OverviewTabView (Timeline & Event Logs)
                  │   └── MatchTimelineWidget
                  │       └── ListView.builder
                  │           └── TimelineEventTile (EventIcon [Goal, Card, Sub], Minute, Details)
                  ├── StatisticsTabView (Visual comparison of stats)
                  │   └── MatchStatsList
                  │       ├── ComparisonStatBar (label: "Possession", home: "58%", away: "42%")
                  │       └── ComparisonStatBar (label: "Shots", home: "14", away: "8")
                  └── LineupsTabView (Lineups lists and MVP feature)
                      └── Column
                          ├── MatchMvpCard (Card detailing the chosen MVP: Avatar, Name, Stats)
                          ├── RosterLineupRow (Home Lineup List vs Away Lineup List)
                          └── CardsLogWidget (Summary table of yellow and red cards logged in the match)
  ```

---

## 7. Navigation & GoRouter Mapping
- `/matches/:id` (`MatchDetailRoute`): Displays match details, statistics, timeline events, and lineups.

---

## 8. State Management & Riverpod Providers
- `matchDetailProvider(String matchId)` (AsyncNotifierProviderFamily): Caches detailed match metadata, including statistics, lineups, and designated MVPs. Refreshes/invalidates on event updates.
- `matchEventsProvider(String matchId)` (StreamProvider): Pulls real-time events or caches list of goals/cards.

---

## 9. Visual Layout & Styling Specs
- **Scoreboard Design**: Centered scoreboard digit card (`#1E1E1E`), high-contrast white digits (`#FFFFFF`) with a pulsing green dot if `LIVE`.
- **Timeline**: A central vertical green line connecting events, with icons colored in theme tints (Green ball for goal, Yellow/Red cards, grey arrows for substitutions).
- **Comparison Stats**: Split progress bar utilizing Vibrant Green for the leading team's segment.
- **Responsiveness & Device Standards**:
  - **Mobile**: Tabs structure: Overview, Statistics, and Lineups are swapped via standard TabBarView.
  - **Tablet/Desktop**: Dual split screen layout. Left column (60% width) renders the Match Header and chronological timeline events list. Right column (40% width) lists the comparative statistics bars stacked above the lineups list and MVP cards.

