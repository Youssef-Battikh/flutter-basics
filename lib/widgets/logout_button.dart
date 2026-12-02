import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/auth_provider.dart';
import '../theme.dart';

/// Header button of the dashboard. Signing out flips the auth state and the
/// router sends the user back to the login page by itself.
class LogoutButton extends ConsumerWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: 40,
      height: 40,
      child: IconButton(
        tooltip: 'Sign out',
        padding: EdgeInsets.zero,
        onPressed: () => ref.read(authProvider.notifier).logout(),
        icon: const Icon(
          Icons.logout,
          size: 20,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}