import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_routes.dart';
import 'providers/auth_provider.dart';
import 'theme.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_message.dart';
import 'widgets/auth_shell.dart';
import 'widgets/auth_text_field.dart';

/// Creates the administrator account (only offered while there is none).
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmation = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _submit() {
    ref
        .read(authProvider.notifier)
        .register(_username.text.trim(), _password.text, _confirmation.text);
  }

  void _back() {
    if (ref.read(authProvider).isBusy) return;
    ref.read(authProvider.notifier).clearError();
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final error = auth.error;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AuthShell(
        title: 'Create account',
        subtitle: 'This will be the administrator of this device.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthTextField(
              label: 'Username',
              controller: _username,
              enabled: !auth.isBusy,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Password',
              controller: _password,
              obscureText: true,
              enabled: !auth.isBusy,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Confirm password',
              controller: _confirmation,
              obscureText: true,
              enabled: !auth.isBusy,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
            if (error != null) ...[
              const SizedBox(height: AppSpacing.md),
              AuthMessage(error),
            ],
            const SizedBox(height: AppSpacing.lg),
            AuthButton(
              label: auth.isBusy ? 'Creating...' : 'Continue',
              isBusy: auth.isBusy,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 48,
              child: TextButton(
                onPressed: auth.isBusy ? null : _back,
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.textSecondary,
                ),
                child: const Text('Back to sign in'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}