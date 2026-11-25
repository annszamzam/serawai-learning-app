class GamificationSummaryModel {
  final int totalXp;
  final int weeklyXp;
  final int weeklyRank;
  final int currentStreak;
  final int longestStreak;
  final int uniquePantunCompleted;
  final int totalSessions;

  const GamificationSummaryModel({
    required this.totalXp,
    required this.weeklyXp,
    required this.weeklyRank,
    required this.currentStreak,
    required this.longestStreak,
    required this.uniquePantunCompleted,
    required this.totalSessions,
  });

  factory GamificationSummaryModel.empty() {
    return const GamificationSummaryModel(
      totalXp: 0,
      weeklyXp: 0,
      weeklyRank: 0,
      currentStreak: 0,
      longestStreak: 0,
      uniquePantunCompleted: 0,
      totalSessions: 0,
    );
  }

  factory GamificationSummaryModel.fromMap(Map<String, dynamic> map) {
    return GamificationSummaryModel(
      totalXp: (map['totalXp'] as num?)?.toInt() ?? 0,
      weeklyXp: (map['weeklyXp'] as num?)?.toInt() ?? 0,
      weeklyRank: (map['weeklyRank'] as num?)?.toInt() ?? 0,
      currentStreak: (map['currentStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (map['longestStreak'] as num?)?.toInt() ?? 0,
      uniquePantunCompleted:
          (map['uniquePantunCompleted'] as num?)?.toInt() ?? 0,
      totalSessions: (map['totalSessions'] as num?)?.toInt() ?? 0,
    );
  }
}
