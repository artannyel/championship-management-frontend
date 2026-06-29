# Tasks Checklist: Authentication & Player Profile (Auth)

This checklist tracks the implementation steps of the Authentication, RBAC, and Player Profile features on both the backend and frontend.

---

## 1. Backend Tasks (Laravel)

### Prep & Migration Tasks
- [ ] Delete default `app/Models/User.php` model.
- [ ] Install Sanctum and publish its assets.
- [ ] Create migration for the `users` table with username, birth date, and profile photo columns.
- [ ] Create migration for the `roles` table.
- [ ] Create migration for the `user_roles` pivot table.
- [ ] Implement `RoleSeeder` to populate system roles (`'admin'`, `'manager'`, `'referee'`, `'player'`).

### Core Code Tasks
- [ ] Implement `User` and `Role` models under `app/Domains/Users/Models/`.
- [ ] Implement DTOs: `UserRegisterDTO` and `UserLoginDTO`.
- [ ] Implement requests: `RegisterRequest` (with `alpha_dash` username check) and `LoginRequest`.
- [ ] Implement repositories: `UserRepositoryInterface` and `UserRepository`.
- [ ] Implement `TokenService` to issue persistent access tokens.
- [ ] Implement actions: `RegisterUserAction.php`, `AuthenticateUserAction.php`, and `LogoutUserAction.php`.
- [ ] Implement `AuthController` handling registration, login, profile, and logout endpoints.
- [ ] Map routes in `routes/api.php` under prefix `v1/auth/`.

### Review & Testing Tasks
- [ ] Confirm no default model conflicts exist.
- [ ] Write integration feature test `tests/Feature/Auth/RegisterTest.php` validating user creation, role assignment, and unique constraint failures.
- [ ] Write feature test `tests/Feature/Auth/LoginTest.php` covering correct credentials and password failures.
- [ ] Run PHPUnit/Pest suite and check outputs.

---

## 2. Frontend Tasks (Flutter)

### Core Code Tasks
- [x] Establish feature folder layout under `lib/src/features/auth/`.
- [x] Create `User` entity and `PlayerProfile` entity.
- [x] Create data models (`UserModel`, `PlayerProfileModel`) with JSON parsers.
- [x] Implement `AuthRemoteDataSource` and `AuthLocalDataSource` (token storage).
- [x] Implement `AuthRepositoryImpl`.
- [x] Build Riverpod session provider `authStateProvider`.
- [x] Build Riverpod async family provider `playerProfileProvider`.
- [x] Register routes and redirect auth guards in `lib/src/core/router/router.dart`.

### UI Presentation Tasks
- [x] Refactor `LoginPage` to use Brazilian Portuguese (pt_BR) for all headers, field labels, button texts, validation messages, and error snackbars.
- [x] Refactor `RegisterPage` to remove the role selector segment, defaulting the registration request to the `"player"` role.
- [x] Implement a real photo upload picker widget on `RegisterPage` (using `image_picker` or `file_picker`) that supports Mobile and Web, and allows selecting `.heic` formats (alongside JPG/PNG).
- [x] Refactor `RegisterPage` to use Brazilian Portuguese (pt_BR) for all headers, field labels, buttons, validation messages, and error snackbars.
- [x] Refactor `PlayerProfilePage` to use Brazilian Portuguese (pt_BR) for all texts, labels, sections, and actions.
- [x] Format the birth date picker display value to Brazilian style (`dd/MM/yyyy`) throughout the UI, while sending the standard `yyyy-MM-dd` format in the API request body.
- [x] Adjust the image picker file limit validation to check for a maximum size of 10MB (`size <= 10 * 1024 * 1024` bytes) and show the correct pt_BR error.
- [x] In `RegisterPage.dart`, attempt to render the selected photo directly using `Image.file`/`Image.memory` and wrap it in an `errorBuilder` property. If the platform natively decodes HEIC (like iOS/Safari), show the preview; otherwise, catch the decoding error and display a clean fallback `Icon(Icons.image, size: 50, color: AppTheme.textSecondary)` placeholder, avoiding rendering crashes.
- [x] In `PlayerProfilePage.dart`, load the profile image from `profilePhotoUrl` using `NetworkImage` for physical URLs. Set the container/CircleAvatar `clipBehavior` to `Clip.antiAlias` for circular cropping, and handle loading/error builders.

### Verification & Testing Tasks
- [x] Verify that all UI texts, validation messages, and error snackbars display correctly in Brazilian Portuguese (pt_BR).
- [x] Verify that the registration form does not display role selection and defaults the role to `"player"`.
- [x] Verify that the image picker correctly handles `.heic` formats on both Mobile and Web platforms, and rejects files exceeding 2MB.
- [x] Run `flutter test` to ensure all tests pass after UI and localization updates.
- [x] Verify that the birth date picker correctly displays as `dd/MM/yyyy` in UI fields, but the outgoing request payload is still formatted as `yyyy-MM-dd`.
- [x] Verify that the file picker validation allows images up to 10MB and correctly blocks files larger than 10MB.
- [x] Verify that picking `.heic` (lowercase) and `.HEIC` (uppercase) files does not cause crashes, successfully renders the image if natively supported, or catches decoding failures using `errorBuilder` to display the fallback placeholder icon.
- [x] Verify that `PlayerProfilePage` profile photo circular cropping uses `Clip.antiAlias` and handles network loading/error fallbacks correctly.
