import '../../core/constants.dart';

class AvatarPreview {
  final String userId;
  final String avatarColorA;
  final String avatarColorB;
  final String? bitmojiAvatarUrl;

  const AvatarPreview({
    required this.userId,
    required this.avatarColorA,
    required this.avatarColorB,
    this.bitmojiAvatarUrl,
  });

  factory AvatarPreview.fromJson(Map<String, dynamic> json) => AvatarPreview(
        userId: json['userId'] as String,
        avatarColorA: json['avatarColorA'] as String,
        avatarColorB: json['avatarColorB'] as String,
        bitmojiAvatarUrl: json['bitmojiAvatarUrl'] as String?,
      );
}

class MyRace {
  final String id;
  final String name;
  final RaceCategory category;
  final String icon;
  final String tileColor;
  final String groupLabel;
  final int yourRank;
  final int playerCount;
  final String timeLeftLabel;
  final DateTime endsAt;
  final List<AvatarPreview> previewAvatars;

  const MyRace({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.tileColor,
    required this.groupLabel,
    required this.yourRank,
    required this.playerCount,
    required this.timeLeftLabel,
    required this.endsAt,
    required this.previewAvatars,
  });

  factory MyRace.fromJson(Map<String, dynamic> json) => MyRace(
        id: json['id'] as String,
        name: json['name'] as String,
        category: RaceCategoryX.fromWire(json['category'] as String),
        icon: json['icon'] as String,
        tileColor: json['tileColor'] as String,
        groupLabel: json['groupLabel'] as String,
        yourRank: json['yourRank'] as int,
        playerCount: json['playerCount'] as int,
        timeLeftLabel: json['timeLeftLabel'] as String,
        endsAt: DateTime.parse(json['endsAt'] as String),
        previewAvatars: (json['previewAvatars'] as List? ?? [])
            .map((e) => AvatarPreview.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class OpenRace {
  final String id;
  final String name;
  final RaceCategory category;
  final String icon;
  final String tileColor;
  final String metaLabel;
  final bool joined;

  const OpenRace({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.tileColor,
    required this.metaLabel,
    required this.joined,
  });

  factory OpenRace.fromJson(Map<String, dynamic> json) => OpenRace(
        id: json['id'] as String,
        name: json['name'] as String,
        category: RaceCategoryX.fromWire(json['category'] as String),
        icon: json['icon'] as String,
        tileColor: json['tileColor'] as String,
        metaLabel: json['metaLabel'] as String,
        joined: json['joined'] as bool,
      );

  OpenRace copyWith({bool? joined}) => OpenRace(
        id: id,
        name: name,
        category: category,
        icon: icon,
        tileColor: tileColor,
        metaLabel: metaLabel,
        joined: joined ?? this.joined,
      );
}

class RaceRow {
  final int rank;
  final String userId;
  final String name;
  final String avatarColorA;
  final String avatarColorB;
  final String? bitmojiAvatarUrl;
  final String score;
  final String subtext;
  final int movement;
  final bool isYou;

  const RaceRow({
    required this.rank,
    required this.userId,
    required this.name,
    required this.avatarColorA,
    required this.avatarColorB,
    this.bitmojiAvatarUrl,
    required this.score,
    required this.subtext,
    required this.movement,
    required this.isYou,
  });

  factory RaceRow.fromJson(Map<String, dynamic> json) => RaceRow(
        rank: json['rank'] as int,
        userId: json['userId'] as String,
        name: json['name'] as String,
        avatarColorA: json['avatarColorA'] as String,
        avatarColorB: json['avatarColorB'] as String,
        bitmojiAvatarUrl: json['bitmojiAvatarUrl'] as String?,
        score: json['score'].toString(),
        subtext: json['subtext'] as String,
        movement: json['movement'] as int,
        isYou: json['isYou'] as bool,
      );
}

class RaceDetail {
  final String id;
  final String name;
  final RaceCategory category;
  final String groupLabel;
  final int playerCount;
  final String timeLeftLabel;
  final DateTime endsAt;
  final List<RaceRow> rows;

  const RaceDetail({
    required this.id,
    required this.name,
    required this.category,
    required this.groupLabel,
    required this.playerCount,
    required this.timeLeftLabel,
    required this.endsAt,
    required this.rows,
  });

  factory RaceDetail.fromJson(Map<String, dynamic> json) => RaceDetail(
        id: json['id'] as String,
        name: json['name'] as String,
        category: RaceCategoryX.fromWire(json['category'] as String? ?? 'mixed'),
        groupLabel: json['groupLabel'] as String,
        playerCount: json['playerCount'] as int,
        timeLeftLabel: json['timeLeftLabel'] as String,
        endsAt: DateTime.parse(json['endsAt'] as String),
        rows: (json['rows'] as List)
            .map((e) => RaceRow.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class PodiumEntry {
  final int place;
  final String userId;
  final String name;
  final String avatarColorA;
  final String avatarColorB;
  final String? bitmojiAvatarUrl;
  final String score;
  final String medal;

  const PodiumEntry({
    required this.place,
    required this.userId,
    required this.name,
    required this.avatarColorA,
    required this.avatarColorB,
    this.bitmojiAvatarUrl,
    required this.score,
    required this.medal,
  });

  factory PodiumEntry.fromJson(Map<String, dynamic> json) => PodiumEntry(
        place: json['place'] as int,
        userId: json['userId'] as String,
        name: json['name'] as String,
        avatarColorA: json['avatarColorA'] as String,
        avatarColorB: json['avatarColorB'] as String,
        bitmojiAvatarUrl: json['bitmojiAvatarUrl'] as String?,
        score: json['score'].toString(),
        medal: json['medal'] as String,
      );
}

class BonusMedal {
  final String emoji;
  final String title;
  final String who;

  const BonusMedal({required this.emoji, required this.title, required this.who});

  factory BonusMedal.fromJson(Map<String, dynamic> json) => BonusMedal(
        emoji: json['emoji'] as String,
        title: json['title'] as String,
        who: json['who'] as String,
      );
}

class PodiumResult {
  final String periodLabel;
  final List<PodiumEntry> podium;
  final List<BonusMedal> bonusMedals;
  final String yourResultLine;

  const PodiumResult({
    required this.periodLabel,
    required this.podium,
    required this.bonusMedals,
    required this.yourResultLine,
  });

  factory PodiumResult.fromJson(Map<String, dynamic> json) => PodiumResult(
        periodLabel: json['periodLabel'] as String,
        podium: (json['podium'] as List)
            .map((e) => PodiumEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        bonusMedals: (json['bonusMedals'] as List)
            .map((e) => BonusMedal.fromJson(e as Map<String, dynamic>))
            .toList(),
        yourResultLine: json['yourResultLine'] as String,
      );
}
