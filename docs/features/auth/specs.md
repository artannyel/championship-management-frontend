# Specification: Authentication & Player Profile (Auth)

This document contains the functional and technical specifications for the Authentication, User Roles, and Player Profile module. It details the Laravel Sanctum persistent backend schema and the Flutter UI, state routing, and visual layouts.

---

## 1. Functional Overview
- **User Authentication**: Secure user registration (sign-up), login (email-based), logout (token invalidation), and profile retrieval.
- **Registration Fields**: Users must register with:
  - Profile Photo (Real image/photo upload picker using `image_picker` or `file_picker` supporting Mobile & Web, including `.heic` formats; emoji avatar selection is NOT used).
  - Name.
  - Email (unique).
  - Username (unique, alphanumeric, no spaces allowed).
  - Birth Date (displayed as `dd/MM/yyyy` in the UI, but converted and sent as `yyyy-MM-dd` in the API payload).
  - Password and Password Confirmation.
  - *Note: Role selector is removed from the UI. Registration defaults to the `player` role.*
- **Persistent Sessions**: Mobile-first design where API access tokens are long-lived (persistent) and stored securely in the client application.
- **Role-Based Access Control (RBAC)**: Users are associated with roles (`admin`, `manager`, `referee`, `player`) authorizing specific actions.
- **Player Profile**: A public/protected screen showing the player's personal details, stats, accomplishments, trophies, and MVP awards.

---

## 2. Database Schema Design (Backend)

### 2.1 Table: `users`
Represents the core user entity.
- **Fields**:
  - `id`: `BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY`
  - `name`: `VARCHAR(255) NOT NULL`
  - `email`: `VARCHAR(255) NOT NULL UNIQUE`
  - `username`: `VARCHAR(100) NOT NULL UNIQUE` (Strictly alphanumeric/dashes, no spaces)
  - `password`: `VARCHAR(255) NOT NULL`
  - `birth_date`: `DATE NOT NULL`
  - `profile_photo_path`: `VARCHAR(255) NULL`
  - `created_at`: `TIMESTAMP NULL`
  - `updated_at`: `TIMESTAMP NULL`
- **Indexes**:
  - `users_email_unique`: Unique index on `email`.
  - `users_username_unique`: Unique index on `username`.

### 2.2 Table: `roles`
Stores system roles.
- **Fields**:
  - `id`: `BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY`
  - `name`: `VARCHAR(50) NOT NULL UNIQUE` (e.g., `'admin'`, `'manager'`, `'referee'`, `'player'`)
  - `created_at`: `TIMESTAMP NULL`
  - `updated_at`: `TIMESTAMP NULL`

### 2.3 Table: `user_roles` (Pivot Table)
- **Fields**:
  - `user_id`: `BIGINT UNSIGNED NOT NULL`
  - `role_id`: `BIGINT UNSIGNED NOT NULL`
- **Constraints**:
  - Foreign Key: `user_id` references `users(id)` ON DELETE CASCADE.
  - Foreign Key: `role_id` references `roles(id)` ON DELETE CASCADE.
  - Primary Key: Composite `(user_id, role_id)`.

### 2.4 Table: `personal_access_tokens` (Sanctum default)
- **Fields**:
  - `id`: `BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY`
  - `tokenable_type`: `VARCHAR(255) NOT NULL`
  - `tokenable_id`: `BIGINT UNSIGNED NOT NULL`
  - `name`: `VARCHAR(255) NOT NULL`
  - `token`: `VARCHAR(64) NOT NULL UNIQUE`
  - `abilities`: `TEXT NULL`
  - `last_used_at`: `TIMESTAMP NULL`
  - `expires_at`: `TIMESTAMP NULL` (Set to `NULL` to ensure persistent tokens)
  - `created_at`: `TIMESTAMP NULL`
  - `updated_at`: `TIMESTAMP NULL`

---

## 3. API Contract Specifications (REST APIs)

All API endpoints are prefixed with `/api/v1`.

### 3.1 `POST /auth/register`
- **Headers**:
  - `Content-Type`: `multipart/form-data`
  - `Accept`: `application/json`
- **Request Body**:
  - `name`: `John Doe` (required, string, max:255)
  - `email`: `johndoe@example.com` (required, email, unique:users,email)
  - `username`: `johndoe` (required, string, max:100, unique:users,username, regex `/^[a-zA-Z0-9_-]+$/` - no spaces)
  - `birth_date`: `1995-10-15` (required, date, format YYYY-MM-DD. Note: the UI displays the date formatted as `dd/MM/yyyy` but converts it to `yyyy-MM-dd` when sending the request)
  - `password`: `SecurePassword123` (required, string, min:8, confirmed)
  - `password_confirmation`: `SecurePassword123`
  - `role`: `player` (required, in:manager,referee,player. Note: role selector is removed from the UI, so frontend defaults this value to `player` in the payload)
  - `profile_photo`: `file` (optional, real image file supporting `.heic` format, validation size limit up to 10MB / 10240kb)
- **Response (201 Created)**:
  ```json
  {
    "token": "1|abc123xyz...",
    "user": {
      "id": 1,
      "name": "John Doe",
      "email": "johndoe@example.com",
      "username": "johndoe",
      "birth_date": "1995-10-15",
      "profile_photo_url": "https://url.com/storage/profiles/photo.png",
      "roles": ["player"],
      "created_at": "2026-06-29T17:00:00.000000Z"
    }
  }
  ```

### 3.2 `POST /auth/login`
- **Request Body**:
  - `email`: `johndoe@example.com` (required, email)
  - `password`: `SecurePassword123` (required)
- **Response (200 OK)**:
  ```json
  {
    "token": "2|def456uvw...",
    "user": {
      "id": 1,
      "name": "John Doe",
      "email": "johndoe@example.com",
      "username": "johndoe",
      "profile_photo_url": "...",
      "roles": ["player"]
    }
  }
  ```

### 3.3 `POST /auth/logout` (Auth Protected)
- **Headers**:
  - `Authorization`: `Bearer <token>`
- **Response (200 OK)**: `{ "message": "Logged out successfully" }`

### 3.4 `GET /players/{id}` (Auth Protected)
Retrieves detailed player profile, achievements, trophies, and stats.
- **Response (200 OK)**:
  ```json
  {
    "id": 1,
    "name": "John Doe",
    "username": "johndoe",
    "profile_photo_url": "...",
    "mvps_count": 5,
    "stats": {
      "goals": 14,
      "assists": 8,
      "matches": 20,
      "win_rate_percentage": 65
    },
    "achievements": [
      { "title": "Top Scorer", "tier": "gold", "championship_name": "Série A 2026" }
    ],
    "trophies": [
      { "id": 501, "championship_name": "Copa Local 2025", "team_name": "Real Futsal", "position": 1 }
    ]
  }
  ```

---

## 4. Backend Architecture & Domain Structure

Resides in `app/Domains/Users/`:
```
app/Domains/Users/
├── Actions/
│   ├── RegisterUserAction.php
│   ├── AuthenticateUserAction.php
│   └── LogoutUserAction.php
├── Controllers/
│   └── AuthController.php
├── Database/
│   ├── Migrations/
│   │   ├── 2014_10_12_000000_create_users_table.php
│   │   ├── 2026_06_29_000001_create_roles_table.php
│   │   └── 2026_06_29_000002_create_user_roles_table.php
│   └── Seeders/
│       └── RoleSeeder.php
├── DTOs/
│   ├── UserRegisterDTO.php
│   └── UserLoginDTO.php
├── Models/
│   ├── User.php
│   └── Role.php
├── Repositories/
│   ├── UserRepositoryInterface.php
│   └── UserRepository.php
├── Requests/
│   ├── RegisterRequest.php
│   └── LoginRequest.php
└── Services/
    └── TokenService.php
```

---

## 5. UI & Widget Hierarchy (Frontend) - All strings in pt_BR

### 5.1 `LoginPage`
A sleek, high-contrast entry screen welcoming the user, localized in Brazilian Portuguese (pt_BR).
- **Widget Hierarchy**:
  ```
  Scaffold (BackgroundColor: #121212)
  └── SafeArea
      └── SingleChildScrollView
          └── Padding (horizontal: 24.0)
              └── Column (crossAxisAlignment: CrossAxisAlignment.stretch)
                  ├── AppLogoWidget (Green Accent #00E676)
                  ├── WelcomeHeaderText ("Bem-vindo de volta!", subtitle: "Insira suas credenciais")
                  ├── Form (Key: _loginFormKey)
                  │   └── Column
                  │       ├── EmailTextFormField (Label: "E-mail", Green focus, icon: Icons.email)
                  │       └── PasswordTextFormField (Label: "Senha", toggleable visibility, icon: Icons.lock)
                  ├── PrimaryGreenButton (text: "Entrar", onPressed: triggerLoginFlow)
                  └── TextButton (text: "Não tem uma conta? Cadastre-se", navigateToRegister)
  ```

### 5.2 `RegisterPage`
A registration screen for new accounts, using a real image picker instead of emoji, without a role selector, and fully localized in pt_BR.
- **Widget Hierarchy**:
  ```
  Scaffold (BackgroundColor: #121212)
  └── SafeArea
      └── SingleChildScrollView
          └── Padding (horizontal: 24.0)
              └── Column
                  ├── BackButton (Green tint)
                  ├── PageHeader ("Criar Conta")
                  ├── Form (Key: _registerFormKey)
                  │   └── Column
                  │       ├── PhotoUploadPickerWidget (Real image upload using image_picker/file_picker, supporting Mobile/Web and .heic formats; validates size <= 10MB; emoji selection is removed)
                  │       ├── NameTextFormField (Label: "Nome", icon: Icons.person)
                  │       ├── EmailTextFormField (Label: "E-mail", icon: Icons.email)
                  │       ├── UsernameTextFormField (Label: "Nome de usuário", icon: Icons.alternate_email, no-space constraint)
                  │       ├── BirthDateTextFormField (Label: "Data de nascimento", Calendar Picker displaying in dd/MM/yyyy format, icon: Icons.calendar_today)
                  │       ├── PasswordTextFormField (Label: "Senha", icon: Icons.lock)
                  │       └── ConfirmPasswordTextFormField (Label: "Confirmar Senha", icon: Icons.lock_outline)
                  ├── PrimaryGreenButton (text: "Cadastrar", onPressed: triggerRegisterFlow)
                  └── TextButton (text: "Já tem uma conta? Entrar", navigateToLogin)
  ```

### 5.3 `PlayerProfilePage`
A screen containing the player's personal stats, accomplishments, trophies, and MVP awards. Localized in pt_BR.
- **Widget Hierarchy**:
  ```
  Scaffold (BackgroundColor: #121212)
  └── CustomScrollView
      ├── SliverAppBar (pinned, expandedHeight: 200, flexibleSpace: PlayerCoverHeader)
      └── SliverList
          └── Column
              ├── PlayerIdentityCard (Avatar, Name, Username, Role/Position tag: "Jogador", Team Badge)
              ├── MVPCounterWidget (Green container, trophy icon: "X vezes MVP")
              ├── StatsGridSection (Jogos, Gols, Assistências, proporção de cartões amarelo/vermelho)
              │   └── GridView.count (crossAxisCount: 2)
              │       ├── StatTile (title: "Gols", value: "14")
              │       ├── StatTile (title: "Assistências", value: "8")
              │       ├── StatTile (title: "Partidas", value: "20")
              │       └── StatTile (title: "Taxa de Vitória", value: "65%")
              ├── AchievementsSection (Conquistas)
              │   └── ListView.builder (horizontal scrolling)
              │       └── AchievementBadge (title: "Artilheiro", icon: BallIcon, tier: Gold)
              ├── TrophiesListSection (Lista de Troféus)
              └── LogoutButton (text: "Sair", Outlined red/green hybrid action)
  ```

---

## 6. Navigation & GoRouter Mapping
All routes are registered in `lib/src/core/router/router.dart`.
- `/login` (`LoginRoute`): Public. Redirects to `/` if authenticated.
- `/register` (`RegisterRoute`): Public.
- `/profile` (`ProfileRoute`): Protected.
- `/players/:id` (`PlayerProfileRoute`): View details of a specific player.

**Redirection Logic (Auth Guard)**:
```dart
String? authRedirectGuard(BuildContext context, GoRouterState state) {
  final authState = ref.read(authStateProvider);
  final isLoggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';

  return authState.maybeWhen(
    authenticated: (_) => isLoggingIn ? '/' : null,
    unauthenticated: () => isLoggingIn ? null : '/login',
    orElse: () => null,
  );
}
```

---

## 7. State Management & Riverpod Providers
- `authStateProvider` (NotifierProvider): Tracks session state. States: `initial`, `loading`, `authenticated(User)`, `unauthenticated`, `error(String)`.
- `playerProfileProvider(String playerId)` (AsyncNotifierProviderFamily): Fetches and caches the profile data of a specific player. Caches for 5 minutes. Auto-invalidates on pull-to-refresh.

---

## 8. Visual Layout & Styling Specs

- **Background Palette**: Primary background `#121212`, secondary cards `#1E1E1E`.
- **Primary Color**: Vibrant Green (`#00E676` or `#1DB954`).
- **Text Theme**: White (`#FFFFFF`) for primary, semi-transparent grey (`#B3B3B3`) for subtitles, and vibrant green for interactive buttons/links.
- **Form Styling**: Rounded borders (`BorderRadius.circular(12)`), focused inputs highlighted in Vibrant Green.
- **Responsiveness & Device Standards**:
  - **Login / Register Pages**: On Tablet/Desktop width viewports, form layout must be centered inside a maximum width container (`max-width: 460px`) to prevent text input fields from stretching excessively across the screen.
  - **Player Profile Page**: 
    - Mobile: Display stats grid in 2x2 layout, vertical scroll list of trophies.
    - Tablet/Desktop: Display stats grid in 4x1 horizontal strip, and split achievements and trophies into a side-by-side split screen view to maximize horizontal space.
  - **Profile Photo Rendering (Player Profile)**:
    - In `PlayerProfilePage`, the profile photo must be loaded from `profilePhotoUrl` using `NetworkImage` (when it's a physical URL).
    - The circular display container (e.g. `CircleAvatar` or `Container` with circular decoration) must use `clipBehavior: Clip.antiAlias` to force proper circular clipping of the loaded image.
    - Implement a loading indicator fallback and a clean fallback widget (like an avatar/person icon) using standard image loading and error builders.

---

## 9. Localization (pt_BR) & Validation Specifications

All UI texts, field labels, validation messages, and error snackbars MUST be in Brazilian Portuguese (pt_BR).

### 9.1 Form Field Labels & Placeholders
- **E-mail**:
  - Label: `"E-mail"`
  - Hint: `"Digite seu e-mail"`
- **Senha**:
  - Label: `"Senha"`
  - Hint: `"Digite sua senha"`
- **Confirmar Senha**:
  - Label: `"Confirmar Senha"`
  - Hint: `"Confirme sua senha"`
- **Nome**:
  - Label: `"Nome"`
  - Hint: `"Digite seu nome completo"`
- **Nome de Usuário (Username)**:
  - Label: `"Nome de usuário"`
  - Hint: `"Ex: joaodoe"`
- **Data de Nascimento**:
  - Label: `"Data de nascimento"`
  - Hint: `"Selecione sua data de nascimento"`

### 9.2 Validation Error Messages
- **Required fields**: `"Este campo é obrigatório."`
- **Invalid Email**: `"Por favor, insira um e-mail válido."`
- **Username checks**:
  - No spaces/special chars (except `-` and `_`): `"O nome de usuário deve conter apenas letras, números, hífen ou underline (sem espaços)."`
- **Password checks**:
  - Minimum length: `"A senha deve ter pelo menos 8 caracteres."`
  - Match error: `"As senhas não coincidem."`
- **Age checks**:
  - Birth date in future or too old: `"Por favor, insira uma data de nascimento válida."`

### 9.3 Action Buttons & UI Text
- **LoginPage**:
  - Header: `"Bem-vindo de volta!"`
  - Subheader: `"Insira suas credenciais para continuar"`
  - Submit Button: `"Entrar"`
  - Navigation Option: `"Não tem uma conta? Cadastre-se"`
- **RegisterPage**:
  - Header: `"Criar Conta"`
  - Submit Button: `"Cadastrar"`
  - Navigation Option: `"Já tem uma conta? Entrar"`
  - Photo picker actions: `"Selecionar foto de perfil"`, `"Alterar foto"`, `"Remover foto"`
- **PlayerProfilePage**:
  - Section titles: `"Estatísticas"`, `"Conquistas"`, `"Troféus"`
  - Stats labels: `"Gols"`, `"Assistências"`, `"Partidas"`, `"Taxa de Vitória"`
  - Action Button: `"Sair"`

### 9.4 Feedback & Error Messages (Snackbars / Dialogs)
- **Login Success**: `"Login realizado com sucesso!"`
- **Login Failure**: `"Falha na autenticação. Verifique seu e-mail e senha."`
- **Registration Success**: `"Cadastro realizado com sucesso!"`
- **Registration Failure**: `"Erro ao realizar o cadastro. Verifique os dados inseridos."`
- **Logout Success**: `"Sessão encerrada com sucesso."`
- **Generic Connection Error**: `"Erro de conexão. Verifique sua internet."`
- **Photo Selection Success**: `"Foto selecionada com sucesso."`
- **Photo Selection Failure / Unsupported**: `"Não foi possível carregar a imagem. Certifique-se de que é um formato válido (JPG, PNG, HEIC) e menor que 10MB."`

### 9.5 HEIC Image File Format Handling & Preview Safety
To ensure that picking `.heic` / `.HEIC` files works perfectly on both Mobile and Web platforms without crashing:
- **Case-Insensitive Extensions**: All file extension checks on the frontend (e.g. validating allowed types) must convert the filename or path string to lowercase before comparison (e.g., `filename.toLowerCase().endsWith('.heic')`). Supported extensions are `.jpg`, `.jpeg`, `.png`, and `.heic`.
- **Render Error Builder & Native HEIC Support**: Instead of using hardcoded extension checks to prevent preview rendering, attempt to render the picked image directly using `Image.file` (on Mobile) or `Image.memory` (on Web). Wrap the image widget with an `errorBuilder` property. If the client device's OS/browser natively decodes HEIC (such as iOS or Safari on macOS), it will render and display correctly. If the platform throws a decoding error, the `errorBuilder` must catch the exception and display a clean fallback icon widget: `Icon(Icons.image, size: 50, color: AppTheme.textSecondary)`, preventing rendering crashes.
- **File Size Validation**: The file size limit validation must strictly check that the file size is less than or equal to 10MB (`size <= 10 * 1024 * 1024` bytes).

