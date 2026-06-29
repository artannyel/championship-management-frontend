class User {
  final int id;
  final String name;
  final String email;
  final String username;
  final String? birthDate;
  final String? profilePhotoUrl;
  final List<String> roles;
  final String? createdAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.username,
    this.birthDate,
    this.profilePhotoUrl,
    required this.roles,
    this.createdAt,
  });

  bool get isPlayer => roles.contains('player');
  bool get isManager => roles.contains('manager');
  bool get isAdmin => roles.contains('admin');
  bool get isReferee => roles.contains('referee');
}
