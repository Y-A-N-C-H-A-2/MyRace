import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/avatar_palette.dart';
import '../core/constants.dart';

/// The MyRace "blob mascot" avatar.
///
/// Renders an asymmetric rounded blob (CSS `46% 54% 52% 48% / 58% 52% 48% 42%`)
/// filled with a two-stop radial gradient (center at ~32% / 28%), with two
/// vertical oval eyes and a bottom-arc mouth. Optionally:
///  - [mood] drives eye height (sleepy = squinting/closed eyes),
///  - [showAccessory] adds the purple "hat/hair" band (hero/profile avatar),
///  - [moodBadge] floats a small white circular emoji badge at bottom-right,
///  - [borderColor]/[borderWidth] draw an outline (used for overlapping
///    participant previews and the podium avatars),
///  - [showFace] can be turned off for tiny decorative blobs.
class BlobAvatar extends StatelessWidget {
  const BlobAvatar({
    super.key,
    required this.size,
    required this.colorA,
    required this.colorB,
    this.mood = Mood.happy,
    this.showAccessory = false,
    this.moodBadge,
    this.borderColor,
    this.borderWidth = 0,
    this.showFace = true,
    this.showInnerShadow = false,
  });

  /// Convenience: build from the API's hex color strings.
  factory BlobAvatar.fromHex({
    Key? key,
    required double size,
    required String colorA,
    required String colorB,
    Mood mood = Mood.happy,
    bool showAccessory = false,
    String? moodBadge,
    Color? borderColor,
    double borderWidth = 0,
    bool showFace = true,
    bool showInnerShadow = false,
  }) {
    return BlobAvatar(
      key: key,
      size: size,
      colorA: AvatarColors.parseHex(colorA),
      colorB: AvatarColors.parseHex(colorB),
      mood: mood,
      showAccessory: showAccessory,
      moodBadge: moodBadge,
      borderColor: borderColor,
      borderWidth: borderWidth,
      showFace: showFace,
      showInnerShadow: showInnerShadow,
    );
  }

  final double size;
  final Color colorA;
  final Color colorB;
  final Mood mood;
  final bool showAccessory;
  final String? moodBadge;
  final Color? borderColor;
  final double borderWidth;
  final bool showFace;
  final bool showInnerShadow;

  @override
  Widget build(BuildContext context) {
    final badgeSize = size * 0.33;
    final blob = CustomPaint(
      size: Size.square(size),
      painter: _BlobPainter(
        colorA: colorA,
        colorB: colorB,
        mood: mood,
        showAccessory: showAccessory,
        borderColor: borderColor,
        borderWidth: borderWidth,
        showFace: showFace,
        showInnerShadow: showInnerShadow,
      ),
    );

    if (moodBadge == null) {
      return SizedBox.square(dimension: size, child: blob);
    }

    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          blob,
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
}

class _BlobPainter extends CustomPainter {
  _BlobPainter({
    required this.colorA,
    required this.colorB,
    required this.mood,
    required this.showAccessory,
    required this.borderColor,
    required this.borderWidth,
    required this.showFace,
    required this.showInnerShadow,
  });

  final Color colorA;
  final Color colorB;
  final Mood mood;
  final bool showAccessory;
  final Color? borderColor;
  final double borderWidth;
  final bool showFace;
  final bool showInnerShadow;

  /// The blob outline: CSS border-radius `46% 54% 52% 48% / 58% 52% 48% 42%`.
  RRect _blobRRect(Size size) {
    final w = size.width;
    final h = size.height;
    return RRect.fromRectAndCorners(
      Offset.zero & size,
      topLeft: Radius.elliptical(0.46 * w, 0.58 * h),
      topRight: Radius.elliptical(0.54 * w, 0.52 * h),
      bottomRight: Radius.elliptical(0.52 * w, 0.48 * h),
      bottomLeft: Radius.elliptical(0.48 * w, 0.42 * h),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rrect = _blobRRect(size);
    final blobPath = Path()..addRRect(rrect);

    // Gradient fill: radial-gradient(circle at 32% 28%, colorA, colorB).
    final fill = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.32 * 2 - 1, 0.28 * 2 - 1),
        radius: 0.95,
        colors: [colorA, colorB],
      ).createShader(Offset.zero & size);
    canvas.drawPath(blobPath, fill);

    // Soft inset shadow (inset -6px -8px 0 rgba(0,0,0,.06) at 92px):
    // blob minus the blob shifted up-left leaves a sliver along the
    // bottom-right edge.
    if (showInnerShadow) {
      final shifted = Path()
        ..addRRect(rrect.shift(Offset(-0.065 * w, -0.087 * h)));
      final sliver = Path.combine(PathOperation.difference, blobPath, shifted);
      canvas.drawPath(
        sliver,
        Paint()..color = Colors.black.withValues(alpha: 0.06),
      );
    }

    if (showFace) {
      final face = Paint()..color = AppColors.text;

      // Eyes: vertical ovals. Sleepy mood squints them nearly shut.
      final eyeW = 0.12 * w;
      final eyeH = (mood == Mood.sleepy ? 0.045 : 0.145) * h;
      final eyeY = 0.345 * h + 0.07 * h; // center of the tall-eye box
      for (final x in [0.26 * w, 0.565 * w]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x + eyeW / 2, eyeY),
              width: eyeW,
              height: eyeH,
            ),
            Radius.circular(eyeW),
          ),
          face,
        );
      }

      // Mouth: a bottom arc (smile).
      final stroke = (0.033 * w).clamp(1.5, 4.0);
      final mouthRect = Rect.fromCenter(
        center: Offset(0.495 * w, 0.585 * h),
        width: 0.24 * w,
        height: 0.16 * h,
      );
      canvas.drawArc(
        mouthRect,
        0.15 * 3.14159,
        0.7 * 3.14159,
        false,
        Paint()
          ..color = AppColors.text
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
    }

    // Accessory "hat/hair" band across the top.
    if (showAccessory) {
      final band = RRect.fromRectAndCorners(
        Rect.fromLTWH(0.326 * w, 0.087 * h, 0.304 * w, 0.13 * h),
        topLeft: Radius.circular(0.109 * w),
        topRight: Radius.circular(0.109 * w),
        bottomLeft: Radius.circular(0.033 * w),
        bottomRight: Radius.circular(0.033 * w),
      );
      canvas.drawRRect(band, Paint()..color = AppColors.purple);
    }

    if (borderColor != null && borderWidth > 0) {
      canvas.drawPath(
        blobPath,
        Paint()
          ..color = borderColor!
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BlobPainter oldDelegate) {
    return colorA != oldDelegate.colorA ||
        colorB != oldDelegate.colorB ||
        mood != oldDelegate.mood ||
        showAccessory != oldDelegate.showAccessory ||
        borderColor != oldDelegate.borderColor ||
        borderWidth != oldDelegate.borderWidth ||
        showFace != oldDelegate.showFace ||
        showInnerShadow != oldDelegate.showInnerShadow;
  }
}
