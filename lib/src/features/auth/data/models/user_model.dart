import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.username,
    super.birthDate,
    super.profilePhotoUrl,
    required super.roles,
    super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      username: json['username'] as String,
      birthDate: json['birth_date'] as String?,
      profilePhotoUrl: json['profile_photo_url'] as String?,
      roles: (json['roles'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'username': username,
      'birth_date': birthDate,
      'profile_photo_url': profilePhotoUrl,
      'roles': roles,
      'created_at': createdAt,
    };
  }
}
