/// Paths of the app, in one place.
class AppRoutes {
  static const String home = '/';
  static const String servers = '/servers';
  static const String performance = '/performance';
  static const String login = '/login';
  static const String pin = '/pin';
  static const String register = '/register';
  static const String setup = '/setup';

  /// Server dashboard with one server selected. `:name` is the server name.
  static const String serverPattern = '/servers/:name';

  static String serverPath(String name) =>
      '/servers/${Uri.encodeComponent(name)}';
}