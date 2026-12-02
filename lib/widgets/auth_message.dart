import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Error line of the login / PIN screens: icon and text side by side (Row).
class AuthMessage extends StatelessWidget {
  const AuthMessage(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.error_outline, size: 18, color: AppColors.critical),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.critical,
              fontSize: 14,
              height: 18 / 14,
            ),
          ),
        ),
      ],
    );
  }
}