import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:qr_boombox/widgets/track_card.dart';

void main() {
  group('TrackCard', () {
    const qrData = 'https://www.hitstergame.com/de/00042';

    // A valid 2x2 PNG used as a stand-in for embedded audio metadata artwork.
    final coverImage = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAYAAABytg0kAAAAEUlEQVR4nGP4z8DwH4QZYAwAR8oH+WdZbrcAAAAASUVORK5CYII=',
    );

    Future<void> pumpTrackCard(
      WidgetTester tester, {
      Uint8List? imageBytes,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: TrackCard(
                data: qrData,
                gamePack: 'hitster-10',
                trackNumber: '00042',
                artist: 'Queen',
                title: 'Bohemian Rhapsody',
                year: 1975,
                imageBytes: imageBytes,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('displays QR code, game pack and track number', (tester) async {
      await pumpTrackCard(tester);

      expect(find.byType(QrImageView), findsOneWidget);
      expect(find.text('hitster-10 · #00042'), findsOneWidget);
      expect(find.text('Queen'), findsNothing);
      expect(find.text('Bohemian Rhapsody'), findsNothing);
    });

    testWidgets('displays embedded cover image instead of QR code',
        (tester) async {
      await pumpTrackCard(tester, imageBytes: coverImage);

      expect(find.byType(Image), findsOneWidget);
      expect(find.byType(QrImageView), findsNothing);
      expect(find.text('hitster-10 · #00042'), findsOneWidget);
    });

    testWidgets('flips to song information and back to QR code',
        (tester) async {
      await pumpTrackCard(tester);

      // Flip to the information side.
      await tester.tap(find.byType(TrackCard));
      await tester.pumpAndSettle();

      expect(find.byType(QrImageView), findsNothing);
      expect(find.text('Queen'), findsOneWidget);
      expect(find.text('1975'), findsOneWidget);
      expect(find.text('Bohemian Rhapsody'), findsOneWidget);

      // Flip back to the QR code.
      await tester.tap(find.byType(TrackCard));
      await tester.pumpAndSettle();

      expect(find.byType(QrImageView), findsOneWidget);
      expect(find.text('hitster-10 · #00042'), findsOneWidget);
    });
  });
}
