import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';
import 'dashboard_page.dart';
import 'login_page.dart';
import 'models/auth_state.dart';
import 'models/server.dart';
import 'pin_page.dart';
import 'providers/auth_provider.dart';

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
      // The dashboard and the server pages are the same screen: no page
      // transition, so selecting a server on a tablet does not slide the page.
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) =>
            const NoTransitionPage<void>(child: DashboardPage()),
      ),
      GoRoute(
        path: AppRoutes.serverPattern,
        // An unknown server name goes back to the dashboard.
        redirect: (context, state) {
          final name = state.pathParameters['name'];
          final known = mockServers.any((server) => server.name == name);
          return known ? null : AppRoutes.home;
        },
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
  switch (status) {
    case AuthStatus.signedOut:
      return location == AppRoutes.login ? null : AppRoutes.login;
    case AuthStatus.awaitingPin:
      return location == AppRoutes.pin ? null : AppRoutes.pin;
    case AuthStatus.authenticated:
      final onAuthPage =
          location == AppRoutes.login || location == AppRoutes.pin;
      return onAuthPage ? AppRoutes.home : null;
  }
}