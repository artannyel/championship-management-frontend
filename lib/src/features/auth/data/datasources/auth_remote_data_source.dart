import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http_parser/http_parser.dart';
import '../models/user_model.dart';
import '../models/player_profile_model.dart';
import 'auth_local_data_source.dart';

class WebImageCache {
  static Uint8List? bytes;
  static String? fileName;
}

abstract class AuthRemoteDataSource {
  Future<UserModel> register({
    required String name,
    required String email,
    required String username,
    required String birthDate,
    required String password,
    required String passwordConfirmation,
    required String role,
    String? profilePhotoPath,
  });

  Future<UserModel> login({
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<PlayerProfileModel> getPlayerProfile(int id);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;
  final AuthLocalDataSource _localDataSource;
  
  // Default base URL loaded from Dart environment variable config
  static const String defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api/v1',
  );

  AuthRemoteDataSourceImpl({
    Dio? dio,
    required AuthLocalDataSource localDataSource,
  })  : _dio = dio ?? Dio(BaseOptions(baseUrl: defaultBaseUrl)),
        _localDataSource = localDataSource {
    // Add interceptor to dynamically append authorization token
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _localDataSource.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers['Accept'] = 'application/json';
          return handler.next(options);
        },
      ),
    );
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String username,
    required String birthDate,
    required String password,
    required String passwordConfirmation,
    required String role,
    String? profilePhotoPath,
  }) async {
    final Map<String, dynamic> data = {
      'name': name,
      'email': email,
      'username': username,
      'birth_date': birthDate,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'role': role,
    };

    if (profilePhotoPath != null && profilePhotoPath.isNotEmpty) {
      if (kIsWeb && WebImageCache.bytes != null) {
        data['profile_photo'] = MultipartFile.fromBytes(
          WebImageCache.bytes!,
          filename: WebImageCache.fileName ?? 'profile.png',
          contentType: (WebImageCache.fileName ?? '').toLowerCase().endsWith('.heic')
              ? MediaType('image', 'heic')
              : MediaType('image', (WebImageCache.fileName ?? 'profile.png').split('.').last),
        );
      } else {
        final fileName = profilePhotoPath.split('/').last;
        data['profile_photo'] = await MultipartFile.fromFile(
          profilePhotoPath,
          filename: fileName,
          contentType: fileName.toLowerCase().endsWith('.heic')
              ? MediaType('image', 'heic')
              : MediaType('image', fileName.split('.').last),
        );
      }
    }

    final formData = FormData.fromMap(data);
    final response = await _dio.post(
      '/auth/register',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );

    final responseData = response.data as Map<String, dynamic>;
    final token = responseData['token'] as String;
    await _localDataSource.saveToken(token);

    return UserModel.fromJson(responseData['user'] as Map<String, dynamic>);
  }

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    final responseData = response.data as Map<String, dynamic>;
    final token = responseData['token'] as String;
    await _localDataSource.saveToken(token);

    return UserModel.fromJson(responseData['user'] as Map<String, dynamic>);
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } finally {
      // Always delete token locally even if server revoking fails
      await _localDataSource.deleteToken();
    }
  }

  @override
  Future<PlayerProfileModel> getPlayerProfile(int id) async {
    final response = await _dio.get('/players/$id');
    return PlayerProfileModel.fromJson(response.data as Map<String, dynamic>);
  }
}

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final localDS = ref.watch(authLocalDataSourceProvider);
  return AuthRemoteDataSourceImpl(localDataSource: localDS);
});
