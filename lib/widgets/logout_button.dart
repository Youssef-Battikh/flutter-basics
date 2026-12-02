import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/auth_provider.dart';
import 'header_icon_button.dart';

/// Header button of the dashboard. Signing out flips the auth state and the
/// router sends the user back to the login page by itself.
class LogoutButton extends ConsumerWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HeaderIconButton(
      icon: Icons.logout,
      tooltip: 'Sign out',
      onPressed: () => ref.read(authProvider.notifier).logout(),
    );
  }
}