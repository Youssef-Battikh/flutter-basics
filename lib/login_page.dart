import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_routes.dart';
import 'providers/auth_provider.dart';
import 'security/validators.dart';
import 'theme.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_message.dart';
import 'widgets/auth_shell.dart';
import 'widgets/auth_text_field.dart';

/// Step 1 of the tunnel: username and password.
///
/// The page never navigates. It calls `login()`; when the password is accepted
/// the status becomes `awaitingPin` and the router moves the user to /pin.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    // Stops here while a field is not valid; the fields show why.
    if (!_formKey.currentState!.validate()) return;

    ref
        .read(authProvider.notifier)
        .login(_username.text.trim(), _password.text);
  }

  void _openRegistration() {
    ref.read(authProvider.notifier).clearError();
    context.go(AppRoutes.register);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final error = auth.error;

    return AuthShell(
      title: 'Sign in',
      subtitle: 'Enter your username and password.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthTextField(
              label: 'Username',
              validator: Validators.loginUsername,
              controller: _username,
              enabled: !auth.isBusy,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Password',
              validator: Validators.loginPassword,
              controller: _password,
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
              label: auth.isBusy ? 'Signing in...' : 'Sign in',
              isBusy: auth.isBusy,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 48,
              child: TextButton(
                onPressed: auth.isBusy ? null : _openRegistration,
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.textSecondary,
                ),
                child: const Text('Create an account'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}