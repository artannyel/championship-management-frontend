import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:championship_management/main.dart';
import 'package:championship_management/src/features/auth/domain/entities/user.dart';
import 'package:championship_management/src/features/auth/domain/entities/player_profile.dart';
import 'package:championship_management/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:championship_management/src/features/auth/presentation/controllers/auth_state_notifier.dart';
import 'package:championship_management/src/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:championship_management/src/features/auth/presentation/pages/login_page.dart';

class MockRouterAuthRepository implements AuthRepository {
  User? stubbedUser;
  String? stubbedToken;
  bool logoutCalled = false;

  @override
  Future<User?> getCachedUser() async => stubbedUser;

  @override
  Future<String?> getCachedToken() async => stubbedToken;

  @override
  Future<User> login({required String email, required String password}) async {
    throw UnimplementedError();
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
  Future<void> logout() async {
    logoutCalled = true;
    stubbedUser = null;
    stubbedToken = null;
  }

  @override
  Future<PlayerProfile> getPlayerProfile(int id) async {
    throw UnimplementedError();
  }
}

void main() {
  testWidgets('Router redirects to login when cache is empty', (WidgetTester tester) async {
    final mockRepo = MockRouterAuthRepository();
    mockRepo.stubbedUser = null;
    mockRepo.stubbedToken = null;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const MyApp(),
      ),
    );

    // Let the microtask checkAuth resolve and GoRouter settle
    await tester.pumpAndSettle();

    // Verify we are redirected to the Login page
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('Router redirects to dashboard when credentials exist in cache', (WidgetTester tester) async {
    final mockRepo = MockRouterAuthRepository();
    mockRepo.stubbedUser = const User(
      id: 10,
      name: 'Neymar Jr',
      email: 'ney@santos.com',
      username: 'neyjr',
      roles: ['player'],
    );
    mockRepo.stubbedToken = 'valid_token_123';

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const MyApp(),
      ),
    );

    // Let checkAuth run and GoRouter redirect
    await tester.pumpAndSettle();

    // Verify we are redirected to Dashboard Home
    expect(find.text('Dashboard Home'), findsOneWidget);
    expect(find.text('View Profile'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);
  });

  testWidgets('Router redirects to login after clicking Sign Out on dashboard', (WidgetTester tester) async {
    final mockRepo = MockRouterAuthRepository();
    mockRepo.stubbedUser = const User(
      id: 10,
      name: 'Neymar Jr',
      email: 'ney@santos.com',
      username: 'neyjr',
      roles: ['player'],
    );
    mockRepo.stubbedToken = 'valid_token_123';

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const MyApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Click Sign Out
    await tester.tap(find.text('Sign Out'));
    
    // Pump and settle to let logout request finish and GoRouter reactively redirect
    await tester.pumpAndSettle();

    // Verify we are back to LoginPage
    expect(find.byType(LoginPage), findsOneWidget);
    expect(mockRepo.logoutCalled, isTrue);
  });
}
