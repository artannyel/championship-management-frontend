# Frontend Rules & Architecture Guidelines

This document defines the frontend-specific rules, workflows, and standards for all agents working on the Flutter/Dart frontend.

---

## 1. Git Workflow & Branching Strategy
- **Integration Branch**: The main development branch is `integration`. All integrations and developer testing happen here.
- **Feature/Task Branches**: For every frontend task, a new branch must be created from `integration` (e.g., `feature/frontend-auth`).
- **Remote Push**: Every local branch must be pushed to the remote repository.
- **Process Flow**:
  1. Create a feature branch.
  2. Implement frontend layers.
  3. Validate with Frontend Reviewer and Frontend Tester.
  4. Merge into `integration` after approval.
  5. Wait for user confirmation of tests on `integration` before starting the next task.

---

## 2. Flutter Feature-Based Architecture
- **Path**: `/championship-management-frontend`
- **Pattern**: Feature-based architecture split into Data, Domain, and Presentation layers.
- **Folder Structure** (within `lib/src/features/<feature_name>/`):
  - `data/`: `datasources/` (API client), `models/` (JSON parsers), `repositories/` (implementations).
  - `domain/`: `entities/` (business models), `repositories/` (contracts), `usecases/` (business logic units).
  - `presentation/`: `controllers/` or `providers/` (Riverpod states), `pages/` (views), `widgets/` (components).
- **Core Compartment** (`lib/src/core/`):
  - Shared models, authentication state, layouts, network (Dio client config), router (GoRouter config), services, theme (Dark/Green configuration), utils, and general UI widgets.
- **Key Libraries**:
  - Router: `go_router`
  - State Management: `flutter_riverpod`
  - HTTP Client: `dio`

---

## 3. UI/UX, Theme & Responsiveness Guidelines
- **Theme**: Dark mode by default. Primary background: `#121212`, secondary cards background: `#1E1E1E`, primary highlights: Vibrant Green (`#00E676` or `#1DB954`).
- **Aesthetic**: Modern, clean, high-contrast, premium, responsive layouts. Avoid basic browser/OS defaults.

### 3.1 Responsiveness Standards (Mobile, Tablet, Desktop)
The application must scale gracefully across Mobile, Tablet, and Desktop screen sizes using adaptive layouts.
1. **Breakpoints**:
   - **Mobile**: Width < 600 dp.
   - **Tablet**: Width between 600 dp and 1024 dp.
   - **Desktop**: Width >= 1024 dp.
2. **Adaptive Navigation Control**:
   - **Mobile**: Use bottom navigation (`BottomNavigationBar` or `NavigationBar`).
   - **Tablet**: Use a lateral navigation rail (`NavigationRail`).
   - **Desktop**: Use a persistent side drawer (`NavigationDrawer`) to maximize horizontal viewport utilization.
3. **Responsive Page Layouts**:
   - Use `LayoutBuilder` or custom responsive widgets (like `ResponsiveLayout`) to swap content configurations.
   - **Form Fields**: Wrap form columns inside max-width constraints on Tablet/Desktop (e.g. Centered container with max-width: 480px) to prevent fields stretching across wide viewports.
   - **Detail Screens & Grids**:
     - Mobile: Single column with vertical scrolling.
     - Tablet/Desktop: Multi-column split views (e.g., show the standings table and round fixtures side-by-side) or GridViews using `SliverGridDelegateWithMaxCrossAxisExtent` for adaptive card listing.
   - **Flexible Elements**: Avoid hardcoded pixel values for layouts. Prefer `Flexible`, `Expanded`, `Spacer`, and `AspectRatio` for fluid scaling.
   - Check and test layout behaviors for overflow errors (yellow/black tape) on all viewport changes.

---

## 4. SDD (Spec-Driven Development) Process
- **Specs (`specs.md`)**: Define widgets, routing, providers, and integration contracts.
- **Plans (`plans.md`)**: Describe step-by-step implementation procedures for frontend.
- **Tasks (`tasks.md`)**: Breakdown of atomic, actionable frontend tasks.
- **Validation**: Reviewer validating layout compliance and responsiveness, Tester validating widget and integration tests.
