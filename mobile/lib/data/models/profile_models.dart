import '../../core/constants.dart';

class Profile {
  final String id;
  final String name;
  final String avatarColorA;
  final String avatarColorB;
  final String? bitmojiAvatarUrl;
  final int level;
  final String levelTitle;
  final int xp;
  final int xpToNext;
  final String xpUnlockHint;
  final int streakDays;
  final Mood mood;
  final String moodBadge;
  final String moodLine;
  final int pointsToday;
  final int totalPoints;

  const Profile({
    required this.id,
    required this.name,
    required this.avatarColorA,
    required this.avatarColorB,
    this.bitmojiAvatarUrl,
    required this.level,
    required this.levelTitle,
    required this.xp,
    required this.xpToNext,
    required this.xpUnlockHint,
    required this.streakDays,
    required this.mood,
    required this.moodBadge,
    required this.moodLine,
    required this.pointsToday,
    required this.totalPoints,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        id: json['id'] as String,
        name: json['name'] as String,
        avatarColorA: json['avatarColorA'] as String,
        avatarColorB: json['avatarColorB'] as String,
        bitmojiAvatarUrl: json['bitmojiAvatarUrl'] as String?,
        level: json['level'] as int,
        levelTitle: json['levelTitle'] as String,
        xp: json['xp'] as int,
        xpToNext: json['xpToNext'] as int,
        xpUnlockHint: json['xpUnlockHint'] as String,
        streakDays: json['streakDays'] as int,
        mood: MoodX.fromWire(json['mood'] as String),
        moodBadge: json['moodBadge'] as String,
        moodLine: json['moodLine'] as String,
        pointsToday: json['pointsToday'] as int,
        totalPoints: json['totalPoints'] as int,
      );

  double get xpFraction => xpToNext == 0 ? 0 : (xp / xpToNext).clamp(0, 1).toDouble();
}

class StatItem {
  final String label;
  final String val;

  const StatItem({required this.label, required this.val});

  factory StatItem.fromJson(Map<String, dynamic> json) => StatItem(
        label: json['label'] as String,
        val: json['val'] as String,
      );
}

class Outfit {
  final String id;
  final String emoji;
  final String label;
  final bool unlocked;
  final String? unlockHint;

  const Outfit({
    required this.id,
    required this.emoji,
    required this.label,
    required this.unlocked,
    this.unlockHint,
  });

  factory Outfit.fromJson(Map<String, dynamic> json) => Outfit(
        id: json['id'] as String,
        emoji: json['emoji'] as String,
        label: json['label'] as String,
        unlocked: json['unlocked'] as bool,
        unlockHint: json['unlockHint'] as String?,
      );
}

class Trophy {
  final String id;
  final String emoji;
  final String label;
  final bool unlocked;

  const Trophy({
    required this.id,
    required this.emoji,
    required this.label,
    required this.unlocked,
  });

  factory Trophy.fromJson(Map<String, dynamic> json) => Trophy(
        id: json['id'] as String,
        emoji: json['emoji'] as String,
        label: json['label'] as String,
        unlocked: json['unlocked'] as bool,
      );
}

class TrophySummary {
  final int gold;
  final int silver;
  final int bronze;

  const TrophySummary({required this.gold, required this.silver, required this.bronze});

  factory TrophySummary.fromJson(Map<String, dynamic> json) => TrophySummary(
        gold: json['gold'] as int,
        silver: json['silver'] as int,
        bronze: json['bronze'] as int,
      );
}

class TrophyCase {
  final TrophySummary summary;
  final List<Trophy> trophies;

  const TrophyCase({required this.summary, required this.trophies});

  factory TrophyCase.fromJson(Map<String, dynamic> json) => TrophyCase(
        summary: TrophySummary.fromJson(json['summary'] as Map<String, dynamic>),
        trophies: (json['trophies'] as List)
            .map((e) => Trophy.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
