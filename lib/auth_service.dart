import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'database/auth_database.dart';
import 'security/totp.dart';

/// Authentication on the device:
///
/// - usernames and bcrypt password hashes in SQLite ([AuthDatabase]);
/// - each user's Authenticator key in Android's encrypted storage.
class AuthService {
  const AuthService();

  static const int pinLength = Totp.digits;

  /// Wrong codes allowed before the user must start again.
  static const int maxPinAttempts = 3;

  static const int minPasswordLength = 8;

  /// bcrypt only reads the first 72 bytes of a password.
  static const int maxPasswordBytes = 72;

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static String _secretKey(String username) => 'totp_secret_$username';

  Future<bool> userExists(String username) async =>
      await AuthDatabase.instance.passwordHash(username) != null;

  // bcrypt is slow on purpose: compute() runs it outside the UI thread.
  Future<String> hashPassword(String password) => compute(_hash, password);

  Future<bool> checkCredentials(String username, String password) async {
    final hash = await AuthDatabase.instance.passwordHash(username);
    if (hash == null) return false;
    return compute(_matches, (password, hash));
  }

  Future<String?> secretOf(String username) =>
      _storage.read(key: _secretKey(username));

  /// Saves a new account. The key is written first, so a user in the database
  /// always has one. An existing user's key is never overwritten.
  Future<void> createAccount(
    String username,
    String passwordHash,
    String secret,
  ) async {
    if (await userExists(username)) {
      throw StateError('That username is already taken.');
    }
    await _storage.write(key: _secretKey(username), value: secret);
    await AuthDatabase.instance.insertUser(username, passwordHash);
  }
}

String _hash(String password) => BCrypt.hashpw(password, BCrypt.gensalt());

bool _matches((String, String) args) => BCrypt.checkpw(args.$1, args.$2);