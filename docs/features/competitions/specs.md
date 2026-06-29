# Specification: Competitions Management

This document defines the functional and technical specifications for the Competitions feature in the Flutter frontend, integrating with the Laravel seasons and divisions endpoints.

---

## 1. Functional Overview
- **Competition Formats**: Supported types are **League** (points table / round-robin) and **Cup** (group stage followed by knockouts, or straight knockouts).
- **Modalities**: Supports Football (Futebol) and Futsal.
- **Seasons Selector**: Users can select which season (current or historical) to view.
- **Divisions Filter**: For leagues with multiple divisions, users can switch views between Series A, Series B, etc.
- **Start New Season**: Managers see a "Start New Season" option once all matches in the active season are completed. Clicking this initializes a new season on the backend, runs the promotion/relegation engine, and redirects the manager to the new active season setup.
- **Access Codes**: Copied from details screen to share with team leaders and players.

---

## 2. UI & Widget Hierarchy

### 2.1 `CompetitionsDashboardPage` (Home/Dashboard)
Lists competitions the user participates in or manages.
- **Widget Hierarchy**:
  ```
  Scaffold (BackgroundColor: #121212)
  ├── CustomAppBar (Title: "Dashboard", Actions: [NotificationIcon, ProfileAvatar])
  └── SafeArea
      └── Padding (horizontal: 16.0)
          └── Column
              ├── QuickStatsSummaryRow (Total competitions, pending matches, win rate)
              ├── ActionButtonsRow
              │   ├── CreateCompetitionButton (text: "New League", icon: Icons.add, color: Green)
              │   └── JoinCompetitionButton (text: "Join Code", icon: Icons.vpn_key, onPressed: openJoinCodeBottomSheet)
              ├── SectionTitle ("Your Competitions")
              └── Expanded
                  └── RefreshIndicator
                      └── ListView.builder
                          └── CompetitionCard (Logo, Name, Type [League/Cup], Member count)
  ```

### 2.2 `CompetitionDetailPage`
Displays detailed standings, groups, or fixtures. Includes filters to toggle seasons and divisions.
- **Widget Hierarchy**:
  ```
  Scaffold (BackgroundColor: #121212)
  ├── CompetitionHeaderSliverAppBar
  │   └── Row (Title, Format Tag, SeasonSelectorDropdown)
  └── DefaultTabController (length: 3)
      └── NestedScrollView
          ├── SliverTabBar (pinned: true, indicatorColor: Green Accent)
          │   └── TabBar [Tab("Ranking"), Tab("Groups"), Tab("Fixtures")]
          └── TabBarView
              ├── RankingTabView (Standard league standings table)
              │   └── Column
              │       ├── DivisionSelectorFilterRow (Horizontal chips to filter Series A, Series B, etc.)
              │       └── Expanded
              │           └── StandingsTable (Header: Pos, Team, P, W, D, L, GD, Pts)
              ├── GroupsTabView (Grid of groups if Cup/Group format)
              │   └── GridView.builder -> GroupCard -> StandingsMiniTable
              ├── FixturesTabView (List of matches grouped by rounds/stages)
              │   └── Column
              │       ├── DivisionSelectorFilterRow (Filters matches by division if applicable)
              │       ├── RoundNavigationRow (Previous Round, "Round 5 of 10", Next Round)
              │       └── ListView.builder -> MatchFixtureCard
  ```

### 2.3 `StartNewSeasonModal`
A dialog visible to the manager when a season completes.
- **Widget Hierarchy**:
  ```
  AlertDialog (Color: #1E1E1E)
  ├── Title ("Conclude Season & Start New Season?")
  ├── Content (Warning detailing reclassification: "X teams will be promoted, Y demoted...")
  ├── Input (TextFormField: New season name, ex: "Season 2")
  └── Actions
      ├── CancelButton
      └── PrimaryGreenButton (text: "Start Season", onPressed: triggerStartNewSeasonFlow)
  ```

### 2.4 `JoinCompetitionBottomSheet`
- **Widget Hierarchy**:
  ```
  Container (Color: #1E1E1E, TopRounded(24))
  └── Padding (all: 24.0)
      └── Column
          ├── SheetTitle ("Join Competition", subtitle: "Enter access code")
          ├── Form (Key: _joinFormKey)
          │   └── AccessCodeTextFormField (uppercase, validation: 6 chars)
          ├── PrimaryGreenButton (text: "Join", onPressed: submitJoinCodeFlow)
  ```

---

## 3. Navigation & GoRouter Mapping
- `/competitions` (`CompetitionsRoute`): Dashboard.
- `/competitions/new` (`CreateCompetitionRoute`): Create form.
- `/competitions/:id` (`CompetitionDetailRoute`): Competition details. Query parameters: `?seasonId=...&divisionId=...` to deep link into a specific season/division.

---

## 4. State Management & Riverpod Providers
- `competitionsDashboardProvider` (AsyncNotifierProvider): Caches dashboard listings.
- `seasonsListProvider(String competitionId)` (AsyncNotifierProviderFamily): Fetches and caches the list of seasons for the competition.
- `activeSeasonProvider(String competitionId)` (AsyncNotifierProviderFamily): Resolves the currently active season ID.
- `divisionsListProvider(String seasonId)` (AsyncNotifierProviderFamily): Fetches divisions associated with a season.
- `standingsProvider(String divisionId)` (AsyncNotifierProviderFamily): Fetches cached standings table for a specific division level. Invalidates when a match is logged.
- `startNewSeasonProvider` (AutoDisposeAsyncNotifier): Manages the transition action submission.

---

## 5. Visual Layout & Styling Specs
- **Colors**: Background `#121212`, Card `#1E1E1E`, Green Accent `#00E676`.
- **Standings Highlight**: The top 4 positions in the standings table feature a subtle green left-border indicator. The bottom 2 positions (relegation zone) feature a subtle orange/red indicator.
- **Header Gradient**: A custom linear gradient from deep black (`#121212`) transitioning into semi-transparent deep emerald green (`#0C2314`) to provide premium visual styling.
- **Responsiveness & Device Standards**:
  - **Dashboard Grid**:
    - Mobile: Single vertical list of competitions.
    - Tablet: 2-column grid utilizing `SliverGridDelegateWithFixedCrossAxisCount`.
    - Desktop: 3 to 4 columns depending on available width.
  - **Competition Details Page**:
    - Mobile: Ranking, Groups, and Fixtures are housed in 3 separate tabs.
    - Tablet/Desktop: Ranking and Fixtures are rendered side-by-side in a split-screen layout (e.g. Ranking 60% width, Fixtures 40% width) to eliminate horizontal whitespace. Navigation rail lateral instead of bottom app bar.
