/// Where the user stands in the sign-in tunnel.
enum AuthStatus {
  /// Nobody is signed in.
  signedOut,

  /// Username and password accepted, the PIN (2FA) is still to be confirmed.
  awaitingPin,

  /// Password and PIN both confirmed: the dashboard is unlocked.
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
  });

  final AuthStatus status;

  /// Set once the password was accepted.
  final String? username;

  /// True while a (simulated) server call is running.
  final bool isBusy;

  /// Message to show on the current screen, if the last attempt failed.
  final String? error;

  /// Wrong PIN codes entered since the password was accepted.
  final int failedPins;

  bool get isAuthenticated => status == AuthStatus.authenticated;
}