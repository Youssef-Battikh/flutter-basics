/// Fake authentication server (demo only, like [DashboardSimulation]).
///
/// It answers after a short delay so the loading state is visible. Replace the
/// two methods with real HTTP calls later; nothing else has to change.
class AuthService {
  const AuthService();

  static const String demoUsername = 'admin';
  static const String demoPassword = 'admin123';
  static const String demoPin = '123456';

  static const int pinLength = 6;

  /// Wrong PIN codes allowed before the user must sign in again.
  static const int maxPinAttempts = 3;

  static const Duration _latency = Duration(milliseconds: 700);

  Future<bool> checkCredentials(String username, String password) async {
    await Future<void>.delayed(_latency);
    return username == demoUsername && password == demoPassword;
  }

  Future<bool> checkPin(String pin) async {
    await Future<void>.delayed(_latency);
    return pin == demoPin;
  }
}