import 'package:flutter/services.dart' show Clipboard;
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

/// Step 2 of the tunnel (2FA): confirm the Google Authenticator code.
///
/// The typed digits only live in this page. `verifyPin()` updates the auth
/// state; when the code is accepted the status becomes `authenticated` and the
/// router moves the user to the dashboard.
class PinPage extends ConsumerStatefulWidget {
  const PinPage({super.key});

  @override
  ConsumerState<PinPage> createState() => _PinPageState();
}

class _PinPageState extends ConsumerState<PinPage> {
  String _pin = '';

  /// Set when the clipboard held something else than a code.
  String? _pasteError;

  bool get _isBusy => ref.read(authProvider).isBusy;

  void _addDigit(String digit) {
    if (_isBusy || _pin.length >= AuthService.pinLength) return;
    setState(() {
      _pin += digit;
      _pasteError = null;
    });
  }

  void _removeDigit() {
    if (_isBusy || _pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _pasteError = null;
    });
  }

  /// Fills the boxes with the code copied from Google Authenticator.
  Future<void> _paste() async {
    if (_isBusy) return;
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted || _isBusy) return;

    // The code may be copied with a space in the middle ("123 456").
    final code = (clipboard?.text ?? '').replaceAll(RegExp(r'\s'), '');
    final isCode = RegExp('^[0-9]{${AuthService.pinLength}}\$').hasMatch(code);

    setState(() {
      if (isCode) _pin = code;
      _pasteError = isCode
          ? null
          : 'Copy the ${AuthService.pinLength}-digit code first.';
    });
  }

  Future<void> _confirm() async {
    final accepted = await ref.read(authProvider.notifier).verifyPin(_pin);
    // On success the page is gone (the router left /pin), so only clear the
    // boxes after a wrong code.
    if (!accepted && mounted) setState(() => _pin = '');
  }

  void _cancel() => ref.read(authProvider.notifier).cancelPin();

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final error = _pasteError ?? auth.error;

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
        subtitle: auth.isRegistering
            ? 'Enter the code shown by Google Authenticator to finish.'
            : 'Enter the ${AuthService.pinLength}-digit code from '
                  'Google Authenticator.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // A long press on the boxes pastes too.
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: _paste,
              child: PinDisplay(
                length: AuthService.pinLength,
                filled: _pin.length,
                hasError: error != null && _pin.isEmpty,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 48,
              child: TextButton.icon(
                onPressed: auth.isBusy ? null : _paste,
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.highlight,
                ),
                icon: const Icon(Icons.content_paste, size: 18),
                label: const Text('Paste code'),
              ),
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
              onPressed: _pin.length == AuthService.pinLength ? _confirm : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 48,
              child: TextButton(
                onPressed: auth.isBusy ? null : _cancel,
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.textSecondary,
                ),
                child: Text(
                  auth.isRegistering ? 'Back to setup key' : 'Back to sign in',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}