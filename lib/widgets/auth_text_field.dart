import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Labelled text field: a Column with the label above a 48 px high field.
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    this.obscureText = false,
    this.enabled = true,
    this.textInputAction,
    this.onSubmitted,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final bool obscureText;
  final bool enabled;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  /// Run by the surrounding [Form]; returns the message to show, or null.
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    final line = snapToPixels(context, 1);

    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color, width: line),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: context.colors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        TextFormField(
          controller: controller,
          enabled: enabled,
          obscureText: obscureText,
          autocorrect: false,
          enableSuggestions: !obscureText,
          textInputAction: textInputAction,
          onFieldSubmitted: onSubmitted,
          validator: validator,
          cursorColor: context.colors.highlight,
          // Line height 20 + vertical padding 2 x 14 = exactly 48 px.
          style: TextStyle(
            color: context.colors.textPrimary,
            fontSize: 16,
            height: 20 / 16,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: context.colors.background,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            enabledBorder: border(context.colors.border),
            disabledBorder: border(context.colors.border),
            focusedBorder: border(context.colors.highlight),
            errorBorder: border(context.colors.critical),
            focusedErrorBorder: border(context.colors.critical),
            errorStyle: TextStyle(color: context.colors.critical),
          ),
        ),
      ],
    );
  }
}