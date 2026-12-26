/// Where the user stands in the sign-in tunnel.
enum AuthStatus {
  /// Nobody is signed in.
  signedOut,

  /// Registration: the key must be added to Google Authenticator.
  awaitingSetup,

  /// The Google Authenticator code (2FA) is still to be confirmed.
  awaitingPin,

  /// Password and code both confirmed: the dashboard is unlocked.
  authenticated,
}

/// Immutable snapshot of the connection, exposed by `authProvider`.
class AuthState {
  const AuthState({
    this.status = AuthStatus.signedOut,
    this.username,
    this.isBusy = false,
    this.error,
    this.failedPins = 0,
    this.setupKey,
  });

  final AuthStatus status;

  /// Set once the password was accepted.
  final String? username;

  /// True while the database or a password hash is being processed.
  final bool isBusy;

  /// Message to show on the current screen, if the last attempt failed.
  final String? error;

  /// Wrong codes entered since the password was accepted.
  final int failedPins;

  /// The new Authenticator key, only while an account is being created.
  final String? setupKey;

  bool get isRegistering => setupKey != null;

  bool get isAuthenticated => status == AuthStatus.authenticated;
}