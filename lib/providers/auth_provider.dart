import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth_service.dart';
import '../models/auth_state.dart';

/// The state of the connection. Widgets watch it, the router redirects on it.
final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

/// Owns every transition of the sign-in tunnel:
///
///   signedOut --login ok--> awaitingPin --verifyPin ok--> authenticated
///       ^                        |                              |
///       +---- cancelPin / too many wrong PINs / logout ---------+
class AuthNotifier extends Notifier<AuthState> {
  static const AuthService _service = AuthService();

  @override
  AuthState build() => const AuthState();

  /// Step 1: username and password.
  Future<void> login(String username, String password) async {
    if (state.isBusy || state.status != AuthStatus.signedOut) return;

    state = const AuthState(isBusy: true);
    final ok = await _service.checkCredentials(username, password);

    state = ok
        ? AuthState(status: AuthStatus.awaitingPin, username: username)
        : const AuthState(error: 'Wrong username or password.');
  }

  /// Step 2 (2FA): PIN code. Returns true when the PIN was accepted.
  Future<bool> verifyPin(String pin) async {
    if (state.isBusy || state.status != AuthStatus.awaitingPin) return false;

    final before = state;
    state = AuthState(
      status: AuthStatus.awaitingPin,
      username: before.username,
      failedPins: before.failedPins,
      isBusy: true,
    );

    final ok = await _service.checkPin(pin);
    if (ok) {
      state = AuthState(
        status: AuthStatus.authenticated,
        username: before.username,
      );
      return true;
    }

    final failed = before.failedPins + 1;
    if (failed >= AuthService.maxPinAttempts) {
      state = const AuthState(
        error: 'Too many wrong PIN codes. Please sign in again.',
      );
    } else {
      final left = AuthService.maxPinAttempts - failed;
      state = AuthState(
        status: AuthStatus.awaitingPin,
        username: before.username,
        failedPins: failed,
        error: 'Wrong PIN. $left ${left == 1 ? 'attempt' : 'attempts'} left.',
      );
    }
    return false;
  }

  /// Leaves the PIN step and goes back to the login page.
  void cancelPin() {
    if (state.status == AuthStatus.awaitingPin && !state.isBusy) {
      state = const AuthState();
    }
  }

  void logout() => state = const AuthState();
}