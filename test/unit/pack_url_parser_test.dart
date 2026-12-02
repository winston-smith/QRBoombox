import 'dart:convert';

import 'package:cbor/simple.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_boombox/utils/url_parser.dart';

const _packUrl = 'https://example.com/packs/mozart.qrj';
const _checksum = 'o0J329mCnO6-Ay4LHCnjzw';
const _password = 'test123';

String _createPackQr({
  Map<String, dynamic>? data,
  String version = '1',
}) {
  final payloadData = data ??
      {
        'url': _packUrl,
        'checksum': _checksum,
        'pw': _password,
      };

  final cbor = const CborSimpleCodec().encode(payloadData);
  final payload = base64Url.encode(cbor).replaceAll('=', '');

  return 'qrboombox://pack?v=$version&d=$payload';
}

void main() {
  group('parsePackUrl', () {
    test('parses a valid version 1 pack URL', () {
      final result = parsePackUrl(Uri.parse(_createPackQr()));

      expect(result, isA<ParsedPack>());

      final data = result!.data;
      expect(data.url, Uri.parse(_packUrl));
      expect(data.id, 'mozart');
      expect(data.expectedChecksum, _checksum);
      expect(data.password, _password);
    });

    test('accepts an HTTP download URL', () {
      final result = parsePackUrl(
        Uri.parse(
          _createPackQr(
            data: {
              'url': 'http://example.com/packs/mozart.qrj',
              'checksum': _checksum,
              'pw': _password,
            },
          ),
        ),
      );

      expect(result, isA<ParsedPack>());
      expect(
        result!.data.url,
        Uri.parse('http://example.com/packs/mozart.qrj'),
      );
    });

    test('returns null for a URI with a different scheme', () {
      expect(
        parsePackUrl(Uri.parse('https://example.com/packs/mozart.qrj')),
        isNull,
      );
    });

    test('returns null for a different QRBoombox host', () {
      expect(
        parsePackUrl(Uri.parse('qrboombox://other?v=1&d=abc')),
        isNull,
      );
    });

    test('returns null for an unsupported pack format version', () {
      expect(
        parsePackUrl(Uri.parse(_createPackQr(version: '2'))),
        isNull,
      );
    });

    test('returns null if the payload is missing', () {
      expect(
        parsePackUrl(Uri.parse('qrboombox://pack?v=1')),
        isNull,
      );
    });

    test('returns null if the payload is empty', () {
      expect(
        parsePackUrl(Uri.parse('qrboombox://pack?v=1&d=')),
        isNull,
      );
    });

    test('returns null for invalid Base64URL data', () {
      expect(
        parsePackUrl(Uri.parse('qrboombox://pack?v=1&d=not-valid-cbor-%')),
        isNull,
      );
    });

    test('returns null for invalid CBOR data', () {
      final payload = base64Url.encode([0xff]).replaceAll('=', '');

      expect(
        parsePackUrl(
          Uri.parse('qrboombox://pack?v=1&d=$payload'),
        ),
        isNull,
      );
    });

    test('returns null if the CBOR payload is not a map', () {
      final cbor = const CborSimpleCodec().encode('not a map');
      final payload = base64Url.encode(cbor).replaceAll('=', '');

      expect(
        parsePackUrl(
          Uri.parse('qrboombox://pack?v=1&d=$payload'),
        ),
        isNull,
      );
    });

    test('returns null if a required field is missing', () {
      for (final data in [
        {
          'checksum': _checksum,
          'pw': _password,
        },
        {
          'url': _packUrl,
          'pw': _password,
        },
        {
          'url': _packUrl,
          'checksum': _checksum,
        },
      ]) {
        expect(
          parsePackUrl(Uri.parse(_createPackQr(data: data))),
          isNull,
        );
      }
    });

    test('returns null if a required field is empty', () {
      for (final data in [
        {
          'url': '',
          'checksum': _checksum,
          'pw': _password,
        },
        {
          'url': _packUrl,
          'checksum': '',
          'pw': _password,
        },
        {
          'url': _packUrl,
          'checksum': _checksum,
          'pw': '',
        },
      ]) {
        expect(
          parsePackUrl(Uri.parse(_createPackQr(data: data))),
          isNull,
        );
      }
    });

    test('returns null if a required field has the wrong type', () {
      for (final data in [
        {
          'url': 123,
          'checksum': _checksum,
          'pw': _password,
        },
        {
          'url': _packUrl,
          'checksum': 123,
          'pw': _password,
        },
        {
          'url': _packUrl,
          'checksum': _checksum,
          'pw': 123,
        },
      ]) {
        expect(
          parsePackUrl(Uri.parse(_createPackQr(data: data))),
          isNull,
        );
      }
    });

    test('returns null for a download URL with an unsupported scheme', () {
      expect(
        parsePackUrl(
          Uri.parse(
            _createPackQr(
              data: {
                'url': 'ftp://example.com/packs/mozart.qrj',
                'checksum': _checksum,
                'pw': _password,
              },
            ),
          ),
        ),
        isNull,
      );
    });

    test('returns null if the download URL has no host', () {
      expect(
        parsePackUrl(
          Uri.parse(
            _createPackQr(
              data: {
                'url': 'https:///packs/mozart.qrj',
                'checksum': _checksum,
                'pw': _password,
              },
            ),
          ),
        ),
        isNull,
      );
    });

    test('returns null if the download URL has no path', () {
      expect(
        parsePackUrl(
          Uri.parse(
            _createPackQr(
              data: {
                'url': 'https://example.com',
                'checksum': _checksum,
                'pw': _password,
              },
            ),
          ),
        ),
        isNull,
      );
    });

    test('returns null if the pack filename has no qrj extension', () {
      expect(
        parsePackUrl(
          Uri.parse(
            _createPackQr(
              data: {
                'url': 'https://example.com/packs/mozart.zip',
                'checksum': _checksum,
                'pw': _password,
              },
            ),
          ),
        ),
        isNull,
      );
    });

    test('returns null if the pack filename is empty', () {
      expect(
        parsePackUrl(
          Uri.parse(
            _createPackQr(
              data: {
                'url': 'https://example.com/packs/.qrj',
                'checksum': _checksum,
                'pw': _password,
              },
            ),
          ),
        ),
        isNull,
      );
    });
  });
}
