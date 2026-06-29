class PlayerProfile {
  final int id;
  final String name;
  final String username;
  final String? profilePhotoUrl;
  final int mvpsCount;
  final PlayerStats stats;
  final List<PlayerAchievement> achievements;
  final List<PlayerTrophy> trophies;

  const PlayerProfile({
    required this.id,
    required this.name,
    required this.username,
    this.profilePhotoUrl,
    required this.mvpsCount,
    required this.stats,
    required this.achievements,
    required this.trophies,
  });
}

class PlayerStats {
  final int goals;
  final int assists;
  final int matches;
  final double winRatePercentage;

  const PlayerStats({
    required this.goals,
    required this.assists,
    required this.matches,
    required this.winRatePercentage,
  });
}

class PlayerAchievement {
  final String title;
  final String tier; // e.g. gold, silver, bronze
  final String championshipName;

  const PlayerAchievement({
    required this.title,
    required this.tier,
    required this.championshipName,
  });
}

class PlayerTrophy {
  final int id;
  final String championshipName;
  final String teamName;
  final int position;

  const PlayerTrophy({
    required this.id,
    required this.championshipName,
    required this.teamName,
    required this.position,
  });
}
