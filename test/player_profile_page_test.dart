import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:championship_management/src/features/auth/domain/entities/player_profile.dart';
import 'package:championship_management/src/features/auth/domain/entities/user.dart';
import 'package:championship_management/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:championship_management/src/features/auth/presentation/pages/player_profile_page.dart';
import 'package:championship_management/src/features/auth/presentation/controllers/player_profile_notifier.dart';
import 'package:championship_management/src/features/auth/presentation/controllers/auth_state_notifier.dart';
import 'package:championship_management/src/features/auth/data/repositories/auth_repository_impl.dart';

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
  testWidgets('PlayerProfilePage renders stats, achievements, and trophies correctly', (WidgetTester tester) async {
    final testProfile = PlayerProfile(
      id: 1,
      name: 'Cristiano Ronaldo',
      username: 'cr7',
      profilePhotoUrl: '⚽',
      mvpsCount: 15,
      stats: const PlayerStats(
        goals: 45,
        assists: 12,
        matches: 30,
        winRatePercentage: 80.0,
      ),
      achievements: const [
        PlayerAchievement(
          title: 'Top Goalscorer',
          tier: 'gold',
          championshipName: 'Champions League',
        ),
      ],
      trophies: const [
        PlayerTrophy(
          id: 101,
          championshipName: 'Serie A',
          teamName: 'Juventus',
          position: 1,
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playerProfileProvider(1).overrideWith((ref) => testProfile),
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
        ],
        child: const MaterialApp(
          home: PlayerProfilePage(playerId: 1),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify profile identity cards in pt_BR
    expect(find.text('Cristiano Ronaldo'), findsOneWidget);
    expect(find.text('@cr7'), findsOneWidget);
    expect(find.text('JOGADOR'), findsOneWidget);

    // Verify MVP counter in pt_BR
    expect(find.text('15 vezes MVP'), findsOneWidget);

    // Verify stats tiles in pt_BR
    expect(find.text('45'), findsOneWidget);
    expect(find.text('Gols'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('Assistências'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    expect(find.text('Partidas'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('Taxa de Vitória'), findsOneWidget);

    // Verify Achievements Section contents in pt_BR
    expect(find.text('Conquistas'), findsOneWidget);
    expect(find.text('Top Goalscorer'), findsOneWidget);
    expect(find.text('Champions League'), findsOneWidget);

    // Verify Trophies Section contents in pt_BR
    expect(find.text('Troféus'), findsOneWidget);
    expect(find.text('1º Lugar'), findsOneWidget);
    expect(find.text('Juventus - Serie A'), findsOneWidget);
  });

  testWidgets('PlayerProfilePage renders loading indicator while profile future is pending', (WidgetTester tester) async {
    final completer = Completer<PlayerProfile>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playerProfileProvider(1).overrideWith((ref) => completer.future),
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
        ],
        child: const MaterialApp(
          home: PlayerProfilePage(playerId: 1),
        ),
      ),
    );

    // Verify loader is visible
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    
    // Complete the future to prevent leaks or hangs
    completer.complete(PlayerProfile(
      id: 1,
      name: 'Cristiano Ronaldo',
      username: 'cr7',
      profilePhotoUrl: '⚽',
      mvpsCount: 15,
      stats: const PlayerStats(goals: 45, assists: 12, matches: 30, winRatePercentage: 80.0),
      achievements: const [],
      trophies: const [],
    ));
    await tester.pumpAndSettle();
  });

  testWidgets('PlayerProfilePage renders error state and can load Demo Mock Data on failure', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playerProfileProvider(1).overrideWith((ref) => Future.error('Network Error')),
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
        ],
        child: const MaterialApp(
          home: PlayerProfilePage(playerId: 1),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify error card details in pt_BR
    expect(find.text('Falha ao carregar o perfil'), findsOneWidget);
    expect(find.text('Network Error'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
    expect(find.text('Dados de Demonstração'), findsOneWidget);

    // Tap Demo Mock Data and verify the profile updates with mock info
    await tester.tap(find.text('Dados de Demonstração'));
    await tester.pumpAndSettle();

    expect(find.text('John Doe (Mock)'), findsOneWidget);
    expect(find.text('@johndoe'), findsOneWidget);
  });

  testWidgets('PlayerProfilePage renders network image for non-emoji profile photo and sets up errorBuilder', (WidgetTester tester) async {
    final testProfile = PlayerProfile(
      id: 1,
      name: 'Cristiano Ronaldo',
      username: 'cr7',
      profilePhotoUrl: 'https://example.com/avatar.jpg',
      mvpsCount: 15,
      stats: const PlayerStats(
        goals: 45,
        assists: 12,
        matches: 30,
        winRatePercentage: 80.0,
      ),
      achievements: const [],
      trophies: const [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playerProfileProvider(1).overrideWith((ref) => testProfile),
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
        ],
        child: const MaterialApp(
          home: PlayerProfilePage(playerId: 1),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify the Image widget is rendered
    final imageFinder = find.byType(Image);
    expect(imageFinder, findsOneWidget);

    final imageWidget = tester.widget<Image>(imageFinder);
    expect(imageWidget.image, isA<NetworkImage>());
    expect((imageWidget.image as NetworkImage).url, 'https://example.com/avatar.jpg');

    // Verify the errorBuilder returns the fallback person Icon
    expect(imageWidget.errorBuilder, isNotNull);
    final fallbackWidget = imageWidget.errorBuilder!(
      tester.element(imageFinder),
      Exception('Failed to load network image'),
      StackTrace.empty,
    );
    expect(fallbackWidget, isA<Icon>());
    expect((fallbackWidget as Icon).icon, Icons.person);
  });
}
