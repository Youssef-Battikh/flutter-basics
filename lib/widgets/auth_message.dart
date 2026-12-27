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
        Icon(Icons.error_outline, size: 18, color: context.colors.critical),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: context.colors.critical,
              fontSize: 14,
              height: 18 / 14,
            ),
          ),
        ),
      ],
    );
  }
}