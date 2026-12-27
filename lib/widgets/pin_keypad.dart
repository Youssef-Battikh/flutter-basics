import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Numeric keypad: a Column of four Rows of Expanded keys.
///
///   1 2 3
///   4 5 6
///   7 8 9
///   _ 0 <
class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.enabled = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final bool enabled;

  static const double keyHeight = 56;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ];

    return Column(
      children: [
        for (final row in rows) ...[
          _KeyRow(
            children: [
              for (final digit in row)
                _PinKey(
                  label: digit,
                  onTap: enabled ? () => onDigit(digit) : null,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        _KeyRow(
          children: [
            const SizedBox.shrink(),
            _PinKey(label: '0', onTap: enabled ? () => onDigit('0') : null),
            _PinKey(
              icon: Icons.backspace_outlined,
              onTap: enabled ? onBackspace : null,
            ),
          ],
        ),
      ],
    );
  }
}

class _KeyRow extends StatelessWidget {
  const _KeyRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: PinKeypad.keyHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            Expanded(child: children[i]),
          ],
        ],
      ),
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({this.label, this.icon, required this.onTap});

  final String? label;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final line = snapToPixels(context, 1);
    final color = onTap == null
        ? context.colors.textSecondary
        : context.colors.textPrimary;

    return Material(
      color: context.colors.background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: context.colors.border, width: line),
      ),
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: icon != null
              ? Icon(icon, size: 22, color: color)
              : Text(
                  label!,
                  style: TextStyle(
                    color: color,
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                  ),
                ),
        ),
      ),
    );
  }
}