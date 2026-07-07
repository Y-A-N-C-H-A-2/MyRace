import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/widgets/blob_avatar.dart';
import 'package:mobile/widgets/user_avatar.dart';

void main() {
  testWidgets('renders the blob when no Bitmoji is linked', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: UserAvatar(size: 40, colorA: '#FFC98A', colorB: '#FF6B35'),
    ));
    expect(find.byType(BlobAvatar), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('renders an image when a Bitmoji URL is present, '
      'falling back to the blob if it fails to load', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: UserAvatar(
        size: 40,
        colorA: '#FFC98A',
        colorB: '#FF6B35',
        bitmojiUrl: 'https://sdk.bitmoji.com/render/panel/nonexistent.png',
      ),
    ));
    expect(find.byType(Image), findsOneWidget);
    // The test HttpClient 400s all network images, so the errorBuilder must
    // have swapped in the blob — the user never sees a broken image.
    await tester.pump();
    expect(find.byType(BlobAvatar), findsOneWidget);
  });
}
