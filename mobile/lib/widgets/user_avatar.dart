import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/constants.dart';
import 'blob_avatar.dart';

/// A user's avatar: their Snapchat **Bitmoji** when linked
/// ([bitmojiUrl] non-null), otherwise the MyRace blob mascot.
///
/// Accepts the full [BlobAvatar] surface so call sites can swap 1:1; the
/// blob-only options (mood eyes, accessory band, face) simply don't apply to
/// the Bitmoji rendering, while [moodBadge], [borderColor] and [borderWidth]
/// apply to both. If the Bitmoji image fails to load, the blob is drawn
/// instead so lists never show broken images.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.size,
    required this.colorA,
    required this.colorB,
    this.bitmojiUrl,
    this.mood = Mood.happy,
    this.showAccessory = false,
    this.moodBadge,
    this.borderColor,
    this.borderWidth = 0,
    this.showFace = true,
    this.showInnerShadow = false,
  });

  final double size;
  final String colorA;
  final String colorB;
  final String? bitmojiUrl;
  final Mood mood;
  final bool showAccessory;
  final String? moodBadge;
  final Color? borderColor;
  final double borderWidth;
  final bool showFace;
  final bool showInnerShadow;

  @override
  Widget build(BuildContext context) {
    final url = bitmojiUrl;
    if (url == null || url.isEmpty) return _blob();

    final image = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        // Soft cream disc behind the (transparent) Bitmoji PNG.
        color: AppColors.primaryLight,
        shape: BoxShape.circle,
        border: borderWidth > 0 && borderColor != null
            ? Border.all(color: borderColor!, width: borderWidth)
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _blob(bare: true),
      ),
    );

    if (moodBadge == null) return image;

    final badgeSize = size * 0.33;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          image,
          Positioned(
            bottom: -size * 0.045,
            right: -size * 0.065,
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                color: AppColors.card,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                moodBadge!,
                style: TextStyle(fontSize: badgeSize * 0.5, height: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// [bare] drops badge/border (already drawn by the image wrapper) when used
  /// as the in-place error fallback inside the circular clip.
  Widget _blob({bool bare = false}) => BlobAvatar.fromHex(
        size: size,
        colorA: colorA,
        colorB: colorB,
        mood: mood,
        showAccessory: showAccessory,
        moodBadge: bare ? null : moodBadge,
        borderColor: bare ? null : borderColor,
        borderWidth: bare ? 0 : borderWidth,
        showFace: showFace,
        showInnerShadow: showInnerShadow,
      );
}
