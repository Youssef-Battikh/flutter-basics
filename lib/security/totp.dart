import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Time-based one-time passwords (RFC 6238), with the settings Google
/// Authenticator uses: HMAC-SHA1, 6 digits, a new code every 30 seconds.
///
/// The app and Google Authenticator share a secret key once (QR code). After
/// that both compute the same code from the key and the clock, offline.
class Totp {
  static const int digits = 6;
  static const int periodSeconds = 30;
  static const String issuer = 'Server Dashboard';

  static const String _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

  /// A new random key: 32 Base32 characters (160 bits).
  static String newSecret() {
    final random = Random.secure();
    return List.generate(32, (_) => _alphabet[random.nextInt(32)]).join();
  }

  /// The address put in the QR code.
  static String uri(String username, String secret) {
    final app = Uri.encodeComponent(issuer);
    final account = Uri.encodeComponent(username);
    return 'otpauth://totp/$app:$account?secret=$secret&issuer=$app';
  }

  /// The code valid at [time].
  static String codeAt(String secret, DateTime time) {
    final step = time.millisecondsSinceEpoch ~/ 1000 ~/ periodSeconds;
    final message = ByteData(8)..setUint64(0, step);
    final hash = Hmac(
      sha1,
      _decodeBase32(secret),
    ).convert(message.buffer.asUint8List()).bytes;

    // "Dynamic truncation": the last 4 bits say where to read 31 bits.
    final offset = hash.last & 0x0f;
    final value =
        ((hash[offset] & 0x7f) << 24) |
        (hash[offset + 1] << 16) |
        (hash[offset + 2] << 8) |
        hash[offset + 3];
    return (value % 1000000).toString().padLeft(digits, '0');
  }

  /// Accepts the current code and the ones just before and after, so a small
  /// clock difference or a slow user is not rejected.
  static bool verify(String secret, String code, {DateTime? now}) {
    final time = now ?? DateTime.now();
    for (final shift in const [-1, 0, 1]) {
      final at = time.add(Duration(seconds: shift * periodSeconds));
      if (codeAt(secret, at) == code) return true;
    }
    return false;
  }

  static List<int> _decodeBase32(String text) {
    final bytes = <int>[];
    var buffer = 0;
    var bits = 0;
    for (var i = 0; i < text.length; i++) {
      buffer = ((buffer << 5) | _alphabet.indexOf(text[i])) & 0xfff;
      bits += 5;
      if (bits >= 8) {
        bits -= 8;
        bytes.add((buffer >> bits) & 0xff);
      }
    }
    return bytes;
  }
}