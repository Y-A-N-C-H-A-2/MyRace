import 'package:flutter/material.dart';

/// Named avatar color pairs from DESIGN_SPEC.md, used for seed/demo people
/// when the backend doesn't return avatarColorA/B for a given name (e.g.
/// local fallbacks). Real screens should prefer the colors returned by the
/// API for each user, which mirror this table server-side.
class AvatarColors {
  AvatarColors._();

  static const Map<String, List<Color>> byName = {
    'Maya': [Color(0xFFFFC98A), Color(0xFFFF6B35)],
    'Sarah': [Color(0xFFC4A5FF), Color(0xFF7C3AED)],
    'Leo': [Color(0xFFFFE29A), Color(0xFFFFB627)],
    'Dev': [Color(0xFFFFA8C5), Color(0xFFF43F72)],
    'Priya': [Color(0xFFB9E8D8), Color(0xFF2FB78E)],
    'Tariq': [Color(0xFFFFB49A), Color(0xFFF04E23)],
    'Emma': [Color(0xFFE4C9FF), Color(0xFFA855F7)],
    'Jonas': [Color(0xFFFFD9A0), Color(0xFFF59E0B)],
    'Zoe': [Color(0xFFFFC3B0), Color(0xFFFB7185)],
    'Ana': [Color(0xFFC9E4FF), Color(0xFF5B8DEF)],
    'Omar': [Color(0xFFD8F0B2), Color(0xFF84CC16)],
  };

  static const fallback = [Color(0xFFC9B49C), Color(0xFFA2846A)];

  static List<Color> forName(String name) => byName[name] ?? fallback;

  static Color parseHex(String hex) {
    var value = hex.replaceAll('#', '');
    if (value.length == 6) value = 'FF$value';
    return Color(int.parse(value, radix: 16));
  }
}
