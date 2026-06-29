# Development Plan: Authentication & Player Profile (Auth)

This document outlines the step-by-step technical implementation stages for the Authentication, User Roles, and Player Profile module on both the Laravel backend and Flutter frontend.

---

## 1. Backend (Laravel) Implementation Plan

### Phase 1: Preparation & Clean Up
1. Delete the default Laravel `app/Models/User.php` file to prevent structural conflicts.
2. Verify that Laravel Sanctum is installed and the `personal_access_tokens` migration is configured.

### Phase 2: Domain Directory Creation
Create the domain folder structure under `app/Domains/Users/`:
- `Actions/`
- `Controllers/`
- `Database/Migrations/`
- `Database/Seeders/`
- `DTOs/`
- `Models/`
- `Repositories/`
- `Requests/`
- `Services/`

### Phase 3: Database & Models Setup
1. Move or create the migration for the `users` table under `app/Domains/Users/Database/Migrations/`. Columns: `id`, `name`, `email`, `username`, `password`, `birth_date`, `profile_photo_path`, timestamps.
2. Create migration for the `roles` table.
3. Create migration for the `user_roles` pivot table.
4. Implement the `User` model in `app/Domains/Users/Models/User.php`. Set up the `roles()` many-to-many relationship.
5. Implement the `Role` model in `app/Domains/Users/Models/Role.php`.
6. Implement `RoleSeeder` to populate standard roles: `admin`, `manager`, `referee`, `player`. Configure the database seeder to run it.

### Phase 4: Repositories & DTOs
1. Create `UserRepositoryInterface` and its Eloquent implementation `UserRepository`. Bind them in a service provider.
2. Create `UserRegisterDTO` and `UserLoginDTO` to handle type-safe payload transfers.

### Phase 5: Business Logic (Actions & Services)
1. Create `TokenService` to issue long-lived personal access tokens (persistent sessions, `expires_at` is set to null).
2. Create `RegisterUserAction`: handles file uploads for `profile_photo`, hashes passwords, registers the user, attaches the role, and returns the token.
3. Create `AuthenticateUserAction`: verifies email/password credentials and issues a new token.
4. Create `LogoutUserAction`: revokes/deletes the user's active token.

### Phase 6: Controllers & Routing
1. Write validation requests: `RegisterRequest` (including regex `alpha_dash` validation for no spaces in username) and `LoginRequest`.
2. Implement `AuthController` calling the appropriate actions.
3. Map API routes in `routes/api.php` under prefix `v1/auth/` and protect the profile/logout routes with Sanctum middleware.

---

## 2. Frontend (Flutter) Implementation Plan

### Phase 1: Models & Data Layer
1. Write the `User` entity inside `lib/src/features/auth/domain/entities/user.dart`.
2. Write the `PlayerProfile` entity inside `lib/src/features/auth/domain/entities/player_profile.dart` (to map stats, achievements list, and trophies).
3. Implement JSON serializable `UserModel` and `PlayerProfileModel` classes.
4. Implement `AuthRemoteDataSource` using Dio to call registration, login, profile, and logout endpoints.
5. Implement `AuthLocalDataSource` leveraging `flutter_secure_storage` to write, read, and delete the user's persistent token.
6. Create `AuthRepositoryImpl` to manage local token lifecycle and remote authorization queries.

### Phase 2: State Management & Navigation Routing
1. Create Riverpod state notifier `authStateProvider` to track the user session (authenticating, authenticated, unauthenticated, error).
2. Create Riverpod async family provider `playerProfileProvider(playerId)` to fetch and cache profile configurations (such as player stats and trophies list).
3. Register routes inside GoRouter `/login`, `/register`, `/profile`, `/players/:id`.
4. Implement `authRedirectGuard` to prevent unauthenticated users from reaching protected screens.

### Phase 3: Presentation UI Screens (pt_BR Localization & Features)
1. Implement form fields, validators, and layout for `LoginPage` and `RegisterPage` inside a max-width container (460px) for desktop/tablet.
   - The birth date input/display must format selected dates as Brazilian `dd/MM/yyyy` style.
   - However, when submitting registration requests, the frontend must format the payload to send the date as standard `yyyy-MM-dd`.
2. Remove the "role" selector from the `RegisterPage` UI and default registration requests to the `"player"` role.
3. Replace any emoji avatar picker with a real photo upload widget using the `image_picker` or `file_picker` package. Ensure it:
   - Works on both Mobile and Web platforms.
   - Case-insensitively validates file extensions (converting path/filename to lowercase before checks) to allow `.heic` (e.g., `.HEIC`), `.jpg`, `.jpeg`, and `.png`.
   - Attempts to render the selected photo directly (using `Image.file` or `Image.memory`). Wrap this rendering code inside an `errorBuilder` property. If the client device's OS/browser natively decodes HEIC (such as iOS or Safari on macOS), the preview displays successfully; otherwise, the `errorBuilder` catches the decoding error and displays a clean fallback `Icon(Icons.image, size: 50, color: AppTheme.textSecondary)` placeholder, preventing UI rendering crashes.
   - Checks size limits (max 10MB, using `size <= 10 * 1024 * 1024` bytes) and updates local state for upload.
4. Ensure all UI text strings, field labels, button texts, validation messages, and error snackbars are written in Brazilian Portuguese (pt_BR) as per the specification.
5. Build the `PlayerProfilePage` displaying user info, MVPs count, scrollable achievements list, and trophies cards grids, fully localized in pt_BR.
   - Load the user's profile photo via `NetworkImage` for physical URLs.
   - Wrap the image rendering in a circular container (e.g. `CircleAvatar` or custom container) configured with `clipBehavior: Clip.antiAlias` to force proper circular cropping.
   - Provide standard loading (`loadingBuilder`) and error fallback (`errorBuilder`) representations.
