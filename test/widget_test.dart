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

class MockAuthRepository implements AuthRepository {
  @override
  Future<User?> getCachedUser() async => null;

  @override
  Future<String?> getCachedToken() async => null;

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
  Future<void> logout() async {}

  @override
  Future<PlayerProfile> getPlayerProfile(int id) async {
    throw UnimplementedError();
  }
}

void main() {
  testWidgets('App launches and displays LoginPage as initial route', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
        ],
        child: const MyApp(),
      ),
    );
    // Wait for the GoRouter routing to settle
    await tester.pumpAndSettle();
    
    // Verify that the login page is shown
    expect(find.byType(LoginPage), findsOneWidget);
  });
}
