import 'package:flutter_test/flutter_test.dart';
import 'package:qr_boombox/utils/url_parser.dart';

void main() {
  group('parseTrackUrl', () {
    test('parses an HTTPS track URL', () {
      const raw = 'https://example.com/de/aaaa0015/00015';

      final result = parseTrackUrl(Uri.parse(raw), raw);

      expect(result, isA<ParsedTrack>());

      final data = result!.data;
      expect(data.host, 'example.com');
      expect(data.folders, ['de', 'aaaa0015']);
      expect(data.trackId, '00015');
      expect(data.raw, raw);
    });

    test('parses an HTTP track URL', () {
      const raw = 'http://example.com/de/aaaa0015/00015';

      final result = parseTrackUrl(Uri.parse(raw), raw);

      expect(result, isA<ParsedTrack>());
      expect(result!.data.host, 'example.com');
      expect(result.data.folders, ['de', 'aaaa0015']);
      expect(result.data.trackId, '00015');
    });

    test('keeps the original raw URL unchanged', () {
      const raw = 'https://example.com/de/aaaa0015/00015?source=qr#track';

      final result = parseTrackUrl(Uri.parse(raw), raw);

      expect(result, isNotNull);
      expect(result!.data.raw, raw);
    });

    test('ignores empty path segments', () {
      const raw = 'https://example.com/de//aaaa0015/00015/';

      final result = parseTrackUrl(Uri.parse(raw), raw);

      expect(result, isNotNull);
      expect(result!.data.folders, ['de', 'aaaa0015']);
      expect(result.data.trackId, '00015');
    });

    test('returns null if the URI has no host', () {
      const raw = 'https:///de/aaaa0015/00015';

      expect(parseTrackUrl(Uri.parse(raw), raw), isNull);
    });

    test('returns null if there are fewer than two path segments', () {
      const hostOnly = 'https://example.com';
      const oneSegment = 'https://example.com/00015';

      expect(
        parseTrackUrl(Uri.parse(hostOnly), hostOnly),
        isNull,
      );
      expect(
        parseTrackUrl(Uri.parse(oneSegment), oneSegment),
        isNull,
      );
    });

    test('returns null for unsupported URI schemes', () {
      const ftp = 'ftp://example.com/de/aaaa0015/00015';
      const file = 'file:///de/aaaa0015/00015';

      expect(parseTrackUrl(Uri.parse(ftp), ftp), isNull);
      expect(parseTrackUrl(Uri.parse(file), file), isNull);
    });
  });
}
