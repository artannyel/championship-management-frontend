import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:championship_management/src/features/auth/domain/entities/user.dart';
import 'package:championship_management/src/features/auth/domain/entities/player_profile.dart';
import 'package:championship_management/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:championship_management/src/features/auth/presentation/controllers/auth_state_notifier.dart';
import 'package:championship_management/src/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:championship_management/src/features/auth/presentation/pages/login_page.dart';

class MockAuthRepository implements AuthRepository {
  bool loginCalled = false;
  Completer<User>? loginCompleter;
  bool shouldThrow = false;
  String exceptionMessage = 'Error';

  @override
  Future<User?> getCachedUser() async => null;

  @override
  Future<String?> getCachedToken() async => null;

  @override
  Future<User> login({required String email, required String password}) async {
    loginCalled = true;
    if (shouldThrow) {
      throw Exception(exceptionMessage);
    }
    if (loginCompleter != null) {
      return loginCompleter!.future;
    }
    return const User(id: 1, name: 'Test', email: 'test@email.com', username: 'test', roles: ['player']);
  }

  @override
  Future<User> register({
    required String name,
    required String email,
    required String username,
    required String birthDate,
    required String password,
    required String passwordConfirmation,
    required String role,
    String? profilePhotoPath,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}

  @override
  Future<PlayerProfile> getPlayerProfile(int id) async {
    throw UnimplementedError();
  }
}

void main() {
  testWidgets('LoginPage renders all form inputs, validates fields, and redirects to signup', (WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const Scaffold(body: Text('Register Screen')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
        ),
      ),
    );

    // Verify Title and Subtitle exist
    expect(find.text('Bem-vindo de volta!'), findsOneWidget);
    expect(find.text('Insira suas credenciais para continuar'), findsOneWidget);

    // Verify Fields exist
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);

    // Verify Sign In Button exists
    expect(find.widgetWithText(ElevatedButton, 'Entrar'), findsOneWidget);

    // Test form validation: press Sign In with empty values
    await tester.tap(find.widgetWithText(ElevatedButton, 'Entrar'));
    await tester.pumpAndSettle();

    // Verify validation errors are shown
    expect(find.text('Este campo é obrigatório.'), findsNWidgets(2));

    // Fill in invalid email format
    await tester.enterText(find.byType(TextFormField).at(0), 'invalidemail');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('Por favor, insira um e-mail válido.'), findsOneWidget);

    // Fill in password that is too short
    await tester.enterText(find.byType(TextFormField).at(0), 'test@email.com');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('A senha deve ter pelo menos 8 caracteres.'), findsOneWidget);

    // Click Sign Up button and verify redirection
    final signUpButton = find.text('Cadastre-se');
    await tester.ensureVisible(signUpButton);
    await tester.tap(signUpButton);
    await tester.pumpAndSettle();

    expect(find.text('Register Screen'), findsOneWidget);
  });

  testWidgets('LoginPage shows loading indicator and disables inputs while loading', (WidgetTester tester) async {
    final mockRepo = MockAuthRepository();
    mockRepo.loginCompleter = Completer<User>();

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginPage(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp.router(
          routerConfig: router,
        ),
      ),
    );

    // Fill in valid details
    await tester.enterText(find.byType(TextFormField).at(0), 'test@email.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');

    // Tap Sign In
    await tester.tap(find.widgetWithText(ElevatedButton, 'Entrar'));
    await tester.pump(); // Start submission

    // Verify loading indicator is displayed inside the button
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Verify input fields are disabled
    final emailField = tester.widget<TextFormField>(find.byType(TextFormField).at(0));
    final passwordField = tester.widget<TextFormField>(find.byType(TextFormField).at(1));
    expect(emailField.enabled, isFalse);
    expect(passwordField.enabled, isFalse);

    // Complete the login
    mockRepo.loginCompleter!.complete(const User(id: 1, name: 'Test', email: 'test@email.com', username: 'test', roles: ['player']));
    await tester.pumpAndSettle();

    // Verify inputs are back to active and loading indicator is gone
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('LoginPage shows SnackBar on AuthErrorState', (WidgetTester tester) async {
    final mockRepo = MockAuthRepository();
    mockRepo.shouldThrow = true;
    mockRepo.exceptionMessage = 'Invalid user or password';

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginPage(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp.router(
          routerConfig: router,
        ),
      ),
    );

    // Fill in valid details
    await tester.enterText(find.byType(TextFormField).at(0), 'test@email.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');

    // Tap Sign In
    await tester.tap(find.widgetWithText(ElevatedButton, 'Entrar'));
    await tester.pumpAndSettle(); // Resolve request and show error

    // Verify error SnackBar is displayed
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Exception: Invalid user or password'), findsOneWidget);
  });
}
