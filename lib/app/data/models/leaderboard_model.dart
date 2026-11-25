class LeaderboardEntryModel {
  final int rank;
  final String displayName;
  final int weeklyXp;
  final int uniquePantunCount;
  final double averageScore;
  final bool isCurrentUser;

  const LeaderboardEntryModel({
    required this.rank,
    required this.displayName,
    required this.weeklyXp,
    required this.uniquePantunCount,
    required this.averageScore,
    required this.isCurrentUser,
  });

  factory LeaderboardEntryModel.fromMap(Map<String, dynamic> map) {
    return LeaderboardEntryModel(
      rank: (map['rank'] as num?)?.toInt() ?? 0,
      displayName: map['displayName']?.toString() ?? 'Pengguna',
      weeklyXp: (map['weeklyXp'] as num?)?.toInt() ?? 0,
      uniquePantunCount:
          (map['uniquePantunCount'] as num?)?.toInt() ?? 0,
      averageScore: (map['averageScore'] as num?)?.toDouble() ?? 0,
      isCurrentUser: map['isCurrentUser'] == true,
    );
  }
}

class LeaderboardModel {
  final String weekId;
  final List<LeaderboardEntryModel> entries;
  final LeaderboardEntryModel? currentUser;

  const LeaderboardModel({
    required this.weekId,
    required this.entries,
    required this.currentUser,
  });

  factory LeaderboardModel.fromMap(Map<String, dynamic> map) {
    final rawEntries = map['entries'];

    final entries = rawEntries is List
        ? rawEntries
            .whereType<Map>()
            .map(
              (item) => LeaderboardEntryModel.fromMap(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList()
        : <LeaderboardEntryModel>[];

    final rawCurrentUser = map['currentUser'];

    return LeaderboardModel(
      weekId: map['weekId']?.toString() ?? '',
      entries: entries,
      currentUser: rawCurrentUser is Map
          ? LeaderboardEntryModel.fromMap(
              Map<String, dynamic>.from(rawCurrentUser),
            )
          : null,
    );
  }
}
