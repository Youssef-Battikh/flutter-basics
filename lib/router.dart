import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';
import 'dashboard_page.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'models/auth_state.dart';
import 'performance_page.dart';
import 'pin_page.dart';
import 'providers/auth_provider.dart';
import 'register_page.dart';
import 'setup_page.dart';

/// The router listens to the auth state: every time the status changes,
/// GoRouter runs [_guard] again and moves the user if needed. That single rule
/// both blocks the dashboard (and the server pages) and redirects after
/// login / 2FA / logout.
final routerProvider = Provider<GoRouter>((ref) {
  final status = ValueNotifier<AuthStatus>(ref.read(authProvider).status);
  ref.listen<AuthStatus>(
    authProvider.select((state) => state.status),
    (_, next) => status.value = next,
  );

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: status,
    redirect: (context, state) =>
        _guard(ref.read(authProvider).status, state.matchedLocation),
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.performance,
        builder: (context, state) => const PerformancePage(),
      ),
      // The dashboard and the server pages are the same screen: no page
      // transition, so selecting a server on a tablet does not slide the page.
      GoRoute(
        path: AppRoutes.servers,
        pageBuilder: (context, state) =>
            const NoTransitionPage<void>(child: DashboardPage()),
      ),
      // The list of servers now comes from the API, so the router cannot know
      // the names. DashboardPage sends an unknown name back to `/` once the
      // data is loaded.
      GoRoute(
        path: AppRoutes.serverPattern,
        pageBuilder: (context, state) => NoTransitionPage<void>(
          child: DashboardPage(selectedServer: state.pathParameters['name']),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.pin,
        builder: (context, state) => const PinPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.setup,
        builder: (context, state) => const SetupPage(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    status.dispose();
  });
  return router;
});

/// Returns where the user must go instead of [location], or null to stay.
String? _guard(AuthStatus status, String location) {
  final onSignedOutPage =
      location == AppRoutes.login || location == AppRoutes.register;

  switch (status) {
    case AuthStatus.signedOut:
      return onSignedOutPage ? null : AppRoutes.login;
    case AuthStatus.awaitingSetup:
      return location == AppRoutes.setup ? null : AppRoutes.setup;
    case AuthStatus.awaitingPin:
      return location == AppRoutes.pin ? null : AppRoutes.pin;
    case AuthStatus.authenticated:
      final onAuthPage =
          onSignedOutPage ||
          location == AppRoutes.setup ||
          location == AppRoutes.pin;
      return onAuthPage ? AppRoutes.home : null;
  }
}