import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_service.dart';
import 'providers/auth_provider.dart';
import 'theme.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_message.dart';
import 'widgets/auth_shell.dart';
import 'widgets/pin_display.dart';
import 'widgets/pin_keypad.dart';

/// Step 2 of the tunnel (2FA): confirm the PIN code.
///
/// The typed digits only live in this page. `verifyPin()` updates the auth
/// state; when the PIN is accepted the status becomes `authenticated` and the
/// router moves the user to the dashboard.
class PinPage extends ConsumerStatefulWidget {
  const PinPage({super.key});

  @override
  ConsumerState<PinPage> createState() => _PinPageState();
}

class _PinPageState extends ConsumerState<PinPage> {
  String _pin = '';

  bool get _isBusy => ref.read(authProvider).isBusy;

  void _addDigit(String digit) {
    if (_isBusy || _pin.length >= AuthService.pinLength) return;
    setState(() => _pin += digit);
  }

  void _removeDigit() {
    if (_isBusy || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _confirm() async {
    final accepted = await ref.read(authProvider.notifier).verifyPin(_pin);
    // On success the page is gone (the router left /pin), so only clear the
    // boxes after a wrong PIN.
    if (!accepted && mounted) setState(() => _pin = '');
  }

  void _cancel() => ref.read(authProvider.notifier).cancelPin();

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final error = auth.error;

    // /pin is reached by a redirect, so it is the only page in the stack: the
    // Android back button would close the app. Catch it and go back to the
    // login page through the state instead (cancelPin ignores it while busy).
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: AuthShell(
        title: 'Two-step verification',
        subtitle:
            'Password accepted. Enter your ${AuthService.pinLength}-digit PIN.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PinDisplay(
              length: AuthService.pinLength,
              filled: _pin.length,
              hasError: error != null && _pin.isEmpty,
            ),
            if (error != null) ...[
              const SizedBox(height: AppSpacing.md),
              AuthMessage(error),
            ],
            const SizedBox(height: AppSpacing.lg),
            PinKeypad(
              enabled: !auth.isBusy,
              onDigit: _addDigit,
              onBackspace: _removeDigit,
            ),
            const SizedBox(height: AppSpacing.lg),
            AuthButton(
              label: auth.isBusy ? 'Verifying...' : 'Confirm',
              isBusy: auth.isBusy,
              onPressed:
                  _pin.length == AuthService.pinLength ? _confirm : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 48,
              child: TextButton(
                onPressed: auth.isBusy ? null : _cancel,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                ),
                child: const Text('Back to sign in'),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Demo PIN: ${AuthService.demoPin}',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}