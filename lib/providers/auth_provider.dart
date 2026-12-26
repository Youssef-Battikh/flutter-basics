import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth_service.dart';
import '../models/auth_state.dart';
import '../security/totp.dart';

/// The state of the connection. Widgets watch it, the router redirects on it.
final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

/// Whether an account exists. Registration is only offered when none does,
/// otherwise anyone holding the phone could create one and get in.
final hasAccountProvider = FutureProvider<bool>(
  (ref) => const AuthService().hasAccount(),
);

/// Owns every transition of the sign-in tunnel:
///
///   sign in:   signedOut --login--> awaitingPin --verifyPin--> authenticated
///   register:  signedOut --register--> awaitingSetup --continueSetup-->
///              awaitingPin --verifyPin--> authenticated (account saved)
class AuthNotifier extends Notifier<AuthState> {
  static const AuthService _service = AuthService();

  /// Authenticator key of the user who is signing in or registering.
  String? _secret;

  /// Only set during a registration: nothing is saved until the first code is
  /// accepted, so an abandoned registration leaves no half-made account.
  String? _newPasswordHash;

  @override
  AuthState build() => const AuthState();

  /// Step 1: username and password.
  Future<void> login(String username, String password) async {
    if (state.isBusy || state.status != AuthStatus.signedOut) return;

    state = const AuthState(isBusy: true);
    try {
      if (!await _service.checkCredentials(username, password)) {
        state = const AuthState(error: 'Wrong username or password.');
        return;
      }
      _secret = await _service.secretOf(username);
      state = _secret == null
          ? const AuthState(
              error: 'Authenticator key lost. Clear the app data and register.',
            )
          : AuthState(status: AuthStatus.awaitingPin, username: username);
    } catch (e) {
      state = AuthState(error: 'Sign in failed: $e');
    }
  }

  /// Creates the account, first part: checks the form and makes the key.
  Future<void> register(
    String username,
    String password,
    String confirmation,
  ) async {
    if (state.isBusy || state.status != AuthStatus.signedOut) return;

    final problem = _formProblem(username, password, confirmation);
    if (problem != null) {
      state = AuthState(error: problem);
      return;
    }

    state = const AuthState(isBusy: true);
    try {
      if (await _service.hasAccount()) {
        state = const AuthState(error: 'An account already exists.');
        return;
      }
      _newPasswordHash = await _service.hashPassword(password);
      _secret = Totp.newSecret();
      state = AuthState(
        status: AuthStatus.awaitingSetup,
        username: username,
        setupKey: _secret,
      );
    } catch (e) {
      state = AuthState(error: 'Registration failed: $e');
    }
  }

  String? _formProblem(String username, String password, String confirmation) {
    if (username.isEmpty) return 'Choose a username.';
    if (password.length < AuthService.minPasswordLength) {
      return 'The password needs at least '
          '${AuthService.minPasswordLength} characters.';
    }
    if (utf8.encode(password).length > AuthService.maxPasswordBytes) {
      return 'The password is too long.';
    }
    if (password != confirmation) return 'The passwords do not match.';
    return null;
  }

  /// The key was added to Google Authenticator: ask for a first code.
  void continueSetup() {
    if (state.status != AuthStatus.awaitingSetup) return;
    state = AuthState(
      status: AuthStatus.awaitingPin,
      username: state.username,
      setupKey: state.setupKey,
    );
  }

  /// Gives up the registration.
  void cancelSetup() {
    if (state.status == AuthStatus.awaitingSetup) _reset();
  }

  /// Step 2 (2FA): Authenticator code. Returns true when it was accepted.
  Future<bool> verifyPin(String code) async {
    final secret = _secret;
    if (state.isBusy ||
        state.status != AuthStatus.awaitingPin ||
        secret == null) {
      return false;
    }

    final before = state;
    final username = before.username!;

    if (!Totp.verify(secret, code)) {
      _rejectCode(before);
      return false;
    }

    final passwordHash = _newPasswordHash;
    if (passwordHash != null) {
      state = AuthState(
        status: AuthStatus.awaitingPin,
        username: username,
        setupKey: before.setupKey,
        isBusy: true,
      );
      try {
        await _service.createAccount(username, passwordHash, secret);
      } catch (e) {
        state = AuthState(
          status: AuthStatus.awaitingPin,
          username: username,
          setupKey: before.setupKey,
          error: 'The account could not be saved: $e',
        );
        return false;
      }
      _newPasswordHash = null;
      ref.invalidate(hasAccountProvider);
    }

    _secret = null;
    state = AuthState(status: AuthStatus.authenticated, username: username);
    return true;
  }

  void _rejectCode(AuthState before) {
    final failed = before.failedPins + 1;
    if (failed < AuthService.maxPinAttempts) {
      final left = AuthService.maxPinAttempts - failed;
      state = AuthState(
        status: AuthStatus.awaitingPin,
        username: before.username,
        setupKey: before.setupKey,
        failedPins: failed,
        error: 'Wrong code. $left ${left == 1 ? 'attempt' : 'attempts'} left.',
      );
    } else if (before.isRegistering) {
      state = AuthState(
        status: AuthStatus.awaitingSetup,
        username: before.username,
        setupKey: before.setupKey,
        error:
            'Too many wrong codes. Check the key in Google Authenticator '
            'and the clock of this device.',
      );
    } else {
      _reset(error: 'Too many wrong codes. Please sign in again.');
    }
  }

  /// Leaves the code step: back to the key when registering, else to login.
  void cancelPin() {
    if (state.status != AuthStatus.awaitingPin || state.isBusy) return;
    if (state.isRegistering) {
      state = AuthState(
        status: AuthStatus.awaitingSetup,
        username: state.username,
        setupKey: state.setupKey,
      );
    } else {
      _reset();
    }
  }

  /// Forgets the error message when moving between login and registration.
  void clearError() {
    if (state.status == AuthStatus.signedOut && !state.isBusy) {
      state = const AuthState();
    }
  }

  void logout() => _reset();

  void _reset({String? error}) {
    _secret = null;
    _newPasswordHash = null;
    state = AuthState(error: error);
  }
}