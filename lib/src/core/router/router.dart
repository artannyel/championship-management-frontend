import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/controllers/auth_state_notifier.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/player_profile_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Use a ChangeNotifier to signal GoRouter when authState changes.
  // This avoids re-creating the GoRouter instance and causing routing loops.
  final listenable = ChangeNotifier();
  
  ref.onDispose(() => listenable.dispose());
  
  ref.listen<AuthState>(authStateProvider, (previous, next) {
    // Notify GoRouter that the redirect guard should run again
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    listenable.notifyListeners();
  });

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: listenable,
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      final isLoggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';

      return authState.maybeWhen(
        authenticated: (user) => isLoggingIn ? '/' : null,
        unauthenticated: () => isLoggingIn ? null : '/login',
        orElse: () => null,
      );
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Dashboard Home',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    final authState = ref.read(authStateProvider);
                    if (authState is AuthAuthenticated) {
                      context.push('/players/${authState.user.id}');
                    } else {
                      context.push('/profile');
                    }
                  },
                  child: const Text('View Profile'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {
                    ref.read(authStateProvider.notifier).logout();
                  },
                  child: const Text('Sign Out'),
                ),
              ],
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) {
          final authState = ref.read(authStateProvider);
          if (authState is AuthAuthenticated) {
            return PlayerProfilePage(playerId: authState.user.id);
          }
          return const Scaffold(
            body: Center(child: Text('Not Authenticated')),
          );
        },
      ),
      GoRoute(
        path: '/players/:id',
        builder: (context, state) {
          final idParam = state.pathParameters['id'];
          final id = int.tryParse(idParam ?? '') ?? 0;
          return PlayerProfilePage(playerId: id);
        },
      ),
    ],
  );
});
