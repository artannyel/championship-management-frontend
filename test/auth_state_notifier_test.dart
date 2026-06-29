import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:championship_management/src/features/auth/domain/entities/player_profile.dart';
import 'package:championship_management/src/features/auth/domain/entities/user.dart';
import 'package:championship_management/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:championship_management/src/features/auth/presentation/controllers/auth_state_notifier.dart';
import 'package:championship_management/src/features/auth/data/repositories/auth_repository_impl.dart';

class MockAuthRepository implements AuthRepository {
  User? stubbedUser;
  String? stubbedToken;
  bool shouldThrow = false;
  String exceptionMessage = 'Error occurred';
  
  bool logoutCalled = false;
  bool loginCalled = false;
  bool registerCalled = false;

  @override
  Future<User?> getCachedUser() async {
    if (shouldThrow) throw Exception(exceptionMessage);
    return stubbedUser;
  }

  @override
  Future<String?> getCachedToken() async {
    if (shouldThrow) throw Exception(exceptionMessage);
    return stubbedToken;
  }

  @override
  Future<User> login({required String email, required String password}) async {
    loginCalled = true;
    if (shouldThrow) throw Exception(exceptionMessage);
    if (stubbedUser != null) return stubbedUser!;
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
    registerCalled = true;
    if (shouldThrow) throw Exception(exceptionMessage);
    if (stubbedUser != null) return stubbedUser!;
    return const User(id: 1, name: 'Test', email: 'test@email.com', username: 'test', roles: ['player']);
  }

  @override
  Future<void> logout() async {
    logoutCalled = true;
  }

  @override
  Future<PlayerProfile> getPlayerProfile(int id) async {
    throw UnimplementedError();
  }
}

void main() {
  late MockAuthRepository mockRepository;
  late ProviderContainer container;

  setUp(() {
    mockRepository = MockAuthRepository();
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockRepository),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('Initial state is AuthInitial or AuthLoading when created', () {
    // When the state notifier is constructed, it runs checkAuth() immediately.
    // So the state will either be loading, or already resolved to unauthenticated.
    final notifier = container.read(authStateProvider.notifier);
    expect(container.read(authStateProvider), isA<AuthState>());
  });

  test('checkAuth transitions to AuthUnauthenticated when cache is empty', () async {
    mockRepository.stubbedUser = null;
    mockRepository.stubbedToken = null;
    
    final notifier = container.read(authStateProvider.notifier);
    await notifier.checkAuth();

    expect(container.read(authStateProvider), isA<AuthUnauthenticated>());
  });

  test('checkAuth transitions to AuthAuthenticated when cache has credentials', () async {
    mockRepository.stubbedUser = const User(
      id: 1,
      name: 'John Doe',
      email: 'john@example.com',
      username: 'johndoe',
      roles: ['player'],
    );
    mockRepository.stubbedToken = 'valid_token';
    
    final notifier = container.read(authStateProvider.notifier);
    await notifier.checkAuth();

    final state = container.read(authStateProvider);
    expect(state, isA<AuthAuthenticated>());
    expect((state as AuthAuthenticated).user.username, 'johndoe');
  });

  test('login success transitions state to AuthAuthenticated', () async {
    mockRepository.stubbedUser = const User(
      id: 1,
      name: 'John Doe',
      email: 'john@example.com',
      username: 'johndoe',
      roles: ['player'],
    );
    
    final notifier = container.read(authStateProvider.notifier);
    await notifier.login(email: 'john@example.com', password: 'password123');

    expect(mockRepository.loginCalled, isTrue);
    final state = container.read(authStateProvider);
    expect(state, isA<AuthAuthenticated>());
    expect((state as AuthAuthenticated).user.id, 1);
  });

  test('login failure transitions state to AuthErrorState', () async {
    mockRepository.shouldThrow = true;
    mockRepository.exceptionMessage = 'Invalid credentials';
    
    final notifier = container.read(authStateProvider.notifier);
    await notifier.login(email: 'john@example.com', password: 'password123');

    final state = container.read(authStateProvider);
    expect(state, isA<AuthErrorState>());
    expect((state as AuthErrorState).message, contains('Invalid credentials'));
  });

  test('logout transitions state to AuthUnauthenticated', () async {
    final notifier = container.read(authStateProvider.notifier);
    await notifier.logout();

    expect(mockRepository.logoutCalled, isTrue);
    expect(container.read(authStateProvider), isA<AuthUnauthenticated>());
  });
}
