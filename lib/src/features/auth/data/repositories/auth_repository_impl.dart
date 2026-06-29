import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/player_profile.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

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
    final user = await _remoteDataSource.register(
      name: name,
      email: email,
      username: username,
      birthDate: birthDate,
      password: password,
      passwordConfirmation: passwordConfirmation,
      role: role,
      profilePhotoPath: profilePhotoPath,
    );
    await _localDataSource.saveUser(user);
    return user;
  }

  @override
  Future<User> login({
    required String email,
    required String password,
  }) async {
    final user = await _remoteDataSource.login(
      email: email,
      password: password,
    );
    await _localDataSource.saveUser(user);
    return user;
  }

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logout();
    } finally {
      await _localDataSource.deleteUser();
      await _localDataSource.deleteToken();
    }
  }

  @override
  Future<PlayerProfile> getPlayerProfile(int id) async {
    return await _remoteDataSource.getPlayerProfile(id);
  }

  @override
  Future<User?> getCachedUser() async {
    return await _localDataSource.getUser();
  }

  @override
  Future<String?> getCachedToken() async {
    return await _localDataSource.getToken();
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteDS = ref.watch(authRemoteDataSourceProvider);
  final localDS = ref.watch(authLocalDataSourceProvider);
  return AuthRepositoryImpl(remoteDataSource: remoteDS, localDataSource: localDS);
});
