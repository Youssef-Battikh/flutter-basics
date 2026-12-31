import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/alert.dart';
import 'auth_provider.dart';

/// Identifies an alert across the refreshes of the dashboard.
String alertId(Alert alert) =>
    '${alert.server}|${alert.createdAt.toIso8601String()}|${alert.message}';

/// Alerts the user swiped away, until the app is closed or another user signs
/// in. The server still has them.
final dismissedAlertsProvider =
    NotifierProvider<DismissedAlertsNotifier, Set<String>>(
      DismissedAlertsNotifier.new,
    );

class DismissedAlertsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    ref.watch(authProvider.select((auth) => auth.username));
    return const {};
  }

  void dismiss(Alert alert) => state = {...state, alertId(alert)};
}