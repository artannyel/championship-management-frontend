import '../entities/user.dart';
import '../entities/player_profile.dart';

abstract class AuthRepository {
  Future<User> register({
    required String name,
    required String email,
    required String username,
    required String birthDate,
    required String password,
    required String passwordConfirmation,
    required String role,
    String? profilePhotoPath,
  });

  Future<User> login({
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<PlayerProfile> getPlayerProfile(int id);

  Future<User?> getCachedUser();

  Future<String?> getCachedToken();
}
