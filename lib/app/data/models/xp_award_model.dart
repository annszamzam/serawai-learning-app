class XpAwardModel {
  final String attemptId;
  final String pantunId;
  final int baseXp;
  final int qualityBonusXp;
  final int discoveryBonusXp;
  final int xpAwarded;
  final int leaderboardXpAwarded;
  final int dailyAttemptNumber;
  final double qualityScore;
  final int totalXp;
  final int weeklyXp;
  final int currentStreak;
  final bool alreadyAwarded;

  const XpAwardModel({
    required this.attemptId,
    required this.pantunId,
    required this.baseXp,
    required this.qualityBonusXp,
    required this.discoveryBonusXp,
    required this.xpAwarded,
    required this.leaderboardXpAwarded,
    required this.dailyAttemptNumber,
    required this.qualityScore,
    required this.totalXp,
    required this.weeklyXp,
    required this.currentStreak,
    required this.alreadyAwarded,
  });

  factory XpAwardModel.fromMap(Map<String, dynamic> map) {
    return XpAwardModel(
      attemptId: map['attemptId']?.toString() ?? '',
      pantunId: map['pantunId']?.toString() ?? '',
      baseXp: (map['baseXp'] as num?)?.toInt() ?? 0,
      qualityBonusXp: (map['qualityBonusXp'] as num?)?.toInt() ?? 0,
      discoveryBonusXp: (map['discoveryBonusXp'] as num?)?.toInt() ?? 0,
      xpAwarded: (map['xpAwarded'] as num?)?.toInt() ?? 0,
      leaderboardXpAwarded:
          (map['leaderboardXpAwarded'] as num?)?.toInt() ?? 0,
      dailyAttemptNumber:
          (map['dailyAttemptNumber'] as num?)?.toInt() ?? 0,
      qualityScore: (map['qualityScore'] as num?)?.toDouble() ?? 0,
      totalXp: (map['totalXp'] as num?)?.toInt() ?? 0,
      weeklyXp: (map['weeklyXp'] as num?)?.toInt() ?? 0,
      currentStreak: (map['currentStreak'] as num?)?.toInt() ?? 0,
      alreadyAwarded: map['alreadyAwarded'] == true,
    );
  }
}
