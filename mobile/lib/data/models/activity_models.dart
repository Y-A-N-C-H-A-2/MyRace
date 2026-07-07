import '../../core/constants.dart';

class TodayStat {
  final RaceCategory category;
  final String icon;
  final num value;
  final num target;
  final String unit;
  final String label;
  final String color;

  const TodayStat({
    required this.category,
    required this.icon,
    required this.value,
    required this.target,
    required this.unit,
    required this.label,
    required this.color,
  });

  factory TodayStat.fromJson(Map<String, dynamic> json) => TodayStat(
        category: RaceCategoryX.fromWire(json['category'] as String),
        icon: json['icon'] as String,
        value: json['value'] as num,
        target: json['target'] as num,
        unit: json['unit'] as String,
        label: json['label'] as String,
        color: json['color'] as String,
      );

  double get fraction => target == 0 ? 0 : (value / target).clamp(0, 1).toDouble();
}

class FeedItem {
  final String id;
  final String userId;
  final String name;
  final String avatarColorA;
  final String avatarColorB;
  final String? bitmojiAvatarUrl;
  final String text;
  final String emoji;
  final String pointsLabel;
  final DateTime createdAt;

  const FeedItem({
    required this.id,
    required this.userId,
    required this.name,
    required this.avatarColorA,
    required this.avatarColorB,
    this.bitmojiAvatarUrl,
    required this.text,
    required this.emoji,
    required this.pointsLabel,
    required this.createdAt,
  });

  factory FeedItem.fromJson(Map<String, dynamic> json) => FeedItem(
        id: json['id'] as String,
        userId: json['userId'] as String,
        name: json['name'] as String,
        avatarColorA: json['avatarColorA'] as String,
        avatarColorB: json['avatarColorB'] as String,
        bitmojiAvatarUrl: json['bitmojiAvatarUrl'] as String?,
        text: json['text'] as String,
        emoji: json['emoji'] as String,
        pointsLabel: json['pointsLabel'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
