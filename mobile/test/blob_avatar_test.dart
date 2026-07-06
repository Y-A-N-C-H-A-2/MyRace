import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/avatar_palette.dart';
import 'package:mobile/core/constants.dart';
import 'package:mobile/widgets/blob_avatar.dart';

void main() {
  group('BlobAvatar', () {
    testWidgets('renders at the requested size', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Center(
            child: BlobAvatar(
              size: 92,
              colorA: Color(0xFFFFC98A),
              colorB: Color(0xFFFF6B35),
            ),
          ),
        ),
      );
      final size = tester.getSize(find.byType(BlobAvatar));
      expect(size, const Size(92, 92));
    });

    testWidgets('shows mood badge overlay when provided', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Center(
            child: BlobAvatar(
              size: 92,
              colorA: Color(0xFFFFC98A),
              colorB: Color(0xFFFF6B35),
              mood: Mood.fired,
              showAccessory: true,
              moodBadge: '🔥',
            ),
          ),
        ),
      );
      expect(find.text('🔥'), findsOneWidget);
    });

    testWidgets('builds from API hex strings', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: BlobAvatar.fromHex(
              size: 40,
              colorA: '#C4A5FF',
              colorB: '#7C3AED',
            ),
          ),
        ),
      );
      expect(find.byType(BlobAvatar), findsOneWidget);
    });
  });

  group('AvatarColors', () {
    test('parses hex strings with and without hash', () {
      expect(AvatarColors.parseHex('#FF6B35'), const Color(0xFFFF6B35));
      expect(AvatarColors.parseHex('FF6B35'), const Color(0xFFFF6B35));
    });

    test('has a pair for every seed cast member', () {
      for (final name in [
        'Maya', 'Sarah', 'Leo', 'Dev', 'Priya', 'Tariq',
        'Emma', 'Jonas', 'Zoe', 'Ana', 'Omar',
      ]) {
        expect(AvatarColors.byName[name], isNotNull, reason: name);
        expect(AvatarColors.byName[name], hasLength(2), reason: name);
      }
    });
  });
}
