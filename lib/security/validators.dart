import 'dart:convert';

/// The rules of the sign-in and sign-up forms. Plain Dart, so they can be
/// used by the form fields and again by `authProvider`. Each returns the
/// message to show, or null when the value is accepted.
class Validators {
  static const int minPasswordLength = 8;

  /// bcrypt only reads the first 72 bytes of a password.
  static const int maxPasswordBytes = 72;

  static String? loginUsername(String? value) =>
      (value ?? '').trim().isEmpty ? 'Enter your username.' : null;

  static String? loginPassword(String? value) =>
      (value ?? '').isEmpty ? 'Enter your password.' : null;

  static String? newUsername(String? value) =>
      (value ?? '').trim().isEmpty ? 'Choose a username.' : null;

  static String? newPassword(String? value) {
    final password = value ?? '';
    if (password.length < minPasswordLength) {
      return 'At least $minPasswordLength characters.';
    }
    if (utf8.encode(password).length > maxPasswordBytes) {
      return 'The password is too long.';
    }
    return null;
  }

  static String? confirmation(String? value, String password) =>
      value == password ? null : 'The passwords do not match.';
}