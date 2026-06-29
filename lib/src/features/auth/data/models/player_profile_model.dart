import '../../domain/entities/player_profile.dart';

class PlayerProfileModel extends PlayerProfile {
  const PlayerProfileModel({
    required super.id,
    required super.name,
    required super.username,
    super.profilePhotoUrl,
    required super.mvpsCount,
    required super.stats,
    required super.achievements,
    required super.trophies,
  });

  factory PlayerProfileModel.fromJson(Map<String, dynamic> json) {
    return PlayerProfileModel(
      id: json['id'] as int,
      name: json['name'] as String,
      username: json['username'] as String,
      profilePhotoUrl: json['profile_photo_url'] as String?,
      mvpsCount: json['mvps_count'] as int? ?? 0,
      stats: PlayerStatsModel.fromJson(json['stats'] as Map<String, dynamic>? ?? {}),
      achievements: (json['achievements'] as List<dynamic>?)
              ?.map((e) => PlayerAchievementModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      trophies: (json['trophies'] as List<dynamic>?)
              ?.map((e) => PlayerTrophyModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class PlayerStatsModel extends PlayerStats {
  const PlayerStatsModel({
    required super.goals,
    required super.assists,
    required super.matches,
    required super.winRatePercentage,
  });

  factory PlayerStatsModel.fromJson(Map<String, dynamic> json) {
    return PlayerStatsModel(
      goals: json['goals'] as int? ?? 0,
      assists: json['assists'] as int? ?? 0,
      matches: json['matches'] as int? ?? 0,
      winRatePercentage: (json['win_rate_percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class PlayerAchievementModel extends PlayerAchievement {
  const PlayerAchievementModel({
    required super.title,
    required super.tier,
    required super.championshipName,
  });

  factory PlayerAchievementModel.fromJson(Map<String, dynamic> json) {
    return PlayerAchievementModel(
      title: json['title'] as String? ?? '',
      tier: json['tier'] as String? ?? '',
      championshipName: json['championship_name'] as String? ?? '',
    );
  }
}

class PlayerTrophyModel extends PlayerTrophy {
  const PlayerTrophyModel({
    required super.id,
    required super.championshipName,
    required super.teamName,
    required super.position,
  });

  factory PlayerTrophyModel.fromJson(Map<String, dynamic> json) {
    return PlayerTrophyModel(
      id: json['id'] as int? ?? 0,
      championshipName: json['championship_name'] as String? ?? '',
      teamName: json['team_name'] as String? ?? '',
      position: json['position'] as int? ?? 0,
    );
  }
}
