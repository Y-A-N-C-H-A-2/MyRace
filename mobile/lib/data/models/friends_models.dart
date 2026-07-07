class FriendGroup {
  final String id;
  final String name;
  final String icon;
  final String tileColor;
  final String memberCountLabel;
  final String badge;

  const FriendGroup({
    required this.id,
    required this.name,
    required this.icon,
    required this.tileColor,
    required this.memberCountLabel,
    required this.badge,
  });

  factory FriendGroup.fromJson(Map<String, dynamic> json) => FriendGroup(
        id: json['id'] as String,
        name: json['name'] as String,
        icon: json['icon'] as String,
        tileColor: json['tileColor'] as String,
        memberCountLabel: json['memberCountLabel'] as String,
        badge: json['badge'] as String,
      );
}

class SuggestedFriend {
  final String id;
  final String name;
  final String avatarColorA;
  final String avatarColorB;
  final String? bitmojiAvatarUrl;
  final String meta;
  final bool added;

  const SuggestedFriend({
    required this.id,
    required this.name,
    required this.avatarColorA,
    required this.avatarColorB,
    this.bitmojiAvatarUrl,
    required this.meta,
    required this.added,
  });

  factory SuggestedFriend.fromJson(Map<String, dynamic> json) => SuggestedFriend(
        id: json['id'] as String,
        name: json['name'] as String,
        avatarColorA: json['avatarColorA'] as String,
        avatarColorB: json['avatarColorB'] as String,
        bitmojiAvatarUrl: json['bitmojiAvatarUrl'] as String?,
        meta: json['meta'] as String,
        added: json['added'] as bool,
      );

  SuggestedFriend copyWith({bool? added}) => SuggestedFriend(
        id: id,
        name: name,
        avatarColorA: avatarColorA,
        avatarColorB: avatarColorB,
        bitmojiAvatarUrl: bitmojiAvatarUrl,
        meta: meta,
        added: added ?? this.added,
      );
}
