
import 'dart:convert';

import 'package:cbor/simple.dart';

typedef ParsedTrackUrl = ({
  String host,
  List<String> folders,
  String trackId,
  String raw,
});

typedef ParsedPackUrl = ({
  Uri url,
  String id,
  String expectedChecksum,
  String password,
});

sealed class ParsedUrl {}

class ParsedTrack extends ParsedUrl {
  final ParsedTrackUrl data;

  ParsedTrack(this.data);
}

class ParsedPack extends ParsedUrl {
  final ParsedPackUrl data;

  ParsedPack(this.data);
}

/// Parses a scanned URL and dispatches it to the appropriate parser.
ParsedUrl? parseUrl(String raw) {
  try {
    final hasScheme =
        RegExp(r'^[a-z][a-zA-Z0-9+.-]*://').hasMatch(raw);

    final uri = Uri.parse(
      hasScheme ? raw : 'https://$raw',
    );

    return parsePackUrl(uri) ?? parseTrackUrl(uri, raw);
  } catch (_) {
    return null;
  }
}

/// Parses a QRJukebox pack URL.
///
/// Format:
/// qrboombox://pack?v=1&d=[base64url-encoded-cbor]
ParsedPack? parsePackUrl(Uri uri) {
  try {
    if (uri.scheme != 'qrboombox' || uri.host != 'pack') {
      return null;
    }

    // Check format version.
    if (uri.queryParameters['v'] != '1') {
      return null;
    }

    final payload = uri.queryParameters['d'];

    if (payload == null || payload.isEmpty) {
      return null;
    }

    // Decode Base64URL (without padding).
    final bytes = base64Url.decode(
      base64Url.normalize(payload),
    );

    // Decode CBOR into native Dart objects.
    final decoded = const CborSimpleCodec().decode(bytes);

    if (decoded is! Map) {
      return null;
    }

    final urlString = decoded['url'];
    final expectedChecksum = decoded['checksum'];
    final password = decoded['pw'];

    if (urlString is! String ||
        expectedChecksum is! String ||
        password is! String ||
        urlString.isEmpty ||
        expectedChecksum.isEmpty ||
        password.isEmpty) {
      return null;
    }

    final packUrl = Uri.parse(urlString);

    // Only HTTP(S) download URLs are accepted.
    if (packUrl.scheme != 'https' && packUrl.scheme != 'http') {
      return null;
    }

    if (packUrl.host.isEmpty || packUrl.pathSegments.isEmpty) {
      return null;
    }

    final filename = packUrl.pathSegments.last;

    if (!filename.toLowerCase().endsWith('.qrj')) {
      return null;
    }

    final id = filename.substring(0, filename.length - 4);

    if (id.isEmpty) {
      return null;
    }

    return ParsedPack((
      url: packUrl,
      id: id,
      expectedChecksum: expectedChecksum,
      password: password,
    ));
  } catch (_) {
    return null;
  }
}

/// Parses a regular track URL.
ParsedTrack? parseTrackUrl(Uri uri, String raw) {
  try {
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return null;
    }

    final segs = uri.pathSegments
        .where((s) => s.isNotEmpty)
        .toList();

    if (uri.host.isEmpty || segs.length < 2) {
      return null;
    }

    return ParsedTrack((
      host: uri.host,
      folders: segs.sublist(0, segs.length - 1),
      trackId: segs.last,
      raw: raw,
    ));
  } catch (_) {
    return null;
  }
}
