import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'providers/auth_provider.dart';
import 'security/totp.dart';
import 'theme.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_message.dart';
import 'widgets/auth_shell.dart';

/// Registration: adds the new key to Google Authenticator, by scanning the QR
/// code from another phone or by copying the key on this one.
class SetupPage extends ConsumerStatefulWidget {
  const SetupPage({super.key});

  @override
  ConsumerState<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends ConsumerState<SetupPage> {
  static const double _qrSize = 200;

  bool _copied = false;

  Future<void> _copy(String key) async {
    await Clipboard.setData(ClipboardData(text: key));
    if (mounted) setState(() => _copied = true);
  }

  void _cancel() => ref.read(authProvider.notifier).cancelSetup();

  /// `ABCD EFGH ...`, easier to type by hand.
  String _grouped(String key) =>
      key.replaceAllMapped(RegExp('.{4}'), (m) => '${m[0]} ').trim();

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final error = auth.error;
    final key = auth.setupKey;
    final username = auth.username;

    // Null for the one frame where the router is leaving this page.
    if (key == null || username == null) return const SizedBox.shrink();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: AuthShell(
        title: 'Set up Google Authenticator',
        subtitle: 'Scan the code, or enter the key below (time based).',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: QrImageView(
                data: Totp.uri(username, key),
                size: _qrSize,
                padding: const EdgeInsets.all(AppSpacing.md),
                backgroundColor: AppColors.qrBackground,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SelectableText(
              _grouped(key),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.colors.textPrimary,
                fontFamily: 'monospace',
                fontSize: 16,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 48,
              child: TextButton(
                onPressed: () => _copy(key),
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.highlight,
                ),
                child: Text(_copied ? 'Key copied' : 'Copy key'),
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              AuthMessage(error),
            ],
            const SizedBox(height: AppSpacing.md),
            AuthButton(
              label: 'I added the key',
              onPressed: ref.read(authProvider.notifier).continueSetup,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 48,
              child: TextButton(
                onPressed: _cancel,
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.textSecondary,
                ),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}