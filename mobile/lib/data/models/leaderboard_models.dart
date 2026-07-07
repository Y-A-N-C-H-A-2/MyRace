class LeaderboardRow {
  final int rank;
  final String userId;
  final String name;
  final String avatarColorA;
  final String avatarColorB;
  final String? bitmojiAvatarUrl;
  final String score;
  final int movement;
  final bool isYou;

  const LeaderboardRow({
    required this.rank,
    required this.userId,
    required this.name,
    required this.avatarColorA,
    required this.avatarColorB,
    this.bitmojiAvatarUrl,
    required this.score,
    required this.movement,
    required this.isYou,
  });

  factory LeaderboardRow.fromJson(Map<String, dynamic> json) => LeaderboardRow(
        rank: json['rank'] as int,
        userId: json['userId'] as String,
        name: json['name'] as String,
        avatarColorA: json['avatarColorA'] as String,
        avatarColorB: json['avatarColorB'] as String,
        bitmojiAvatarUrl: json['bitmojiAvatarUrl'] as String?,
        score: json['score'].toString(),
        movement: json['movement'] as int,
        isYou: json['isYou'] as bool,
      );
}

enum LeaderboardCategory { overall, steps, pages, gym }

extension LeaderboardCategoryX on LeaderboardCategory {
  String get wireValue => switch (this) {
        LeaderboardCategory.overall => 'overall',
        LeaderboardCategory.steps => 'steps',
        LeaderboardCategory.pages => 'pages',
        LeaderboardCategory.gym => 'gym',
      };

  String get label => switch (this) {
        LeaderboardCategory.overall => 'Overall',
        LeaderboardCategory.steps => 'Steps',
        LeaderboardCategory.pages => 'Pages',
        LeaderboardCategory.gym => 'Gym',
      };

  String get icon => switch (this) {
        LeaderboardCategory.overall => '⭐',
        LeaderboardCategory.steps => '👟',
        LeaderboardCategory.pages => '📖',
        LeaderboardCategory.gym => '💪',
      };
}
