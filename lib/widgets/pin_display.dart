import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The PIN boxes: a Row of [length] equal Expanded boxes, so they shrink or
/// grow with the card width. The first [filled] boxes show a dot.
class PinDisplay extends StatelessWidget {
  const PinDisplay({
    super.key,
    required this.length,
    required this.filled,
    this.hasError = false,
  });

  final int length;
  final int filled;
  final bool hasError;

  static const double boxHeight = 56;

  @override
  Widget build(BuildContext context) {
    final line = snapToPixels(context, 1);

    return Row(
      children: [
        for (var i = 0; i < length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _PinBox(
              isFilled: i < filled,
              isNext: i == filled,
              hasError: hasError,
              line: line,
            ),
          ),
        ],
      ],
    );
  }
}

class _PinBox extends StatelessWidget {
  const _PinBox({
    required this.isFilled,
    required this.isNext,
    required this.hasError,
    required this.line,
  });

  final bool isFilled;
  final bool isNext;
  final bool hasError;
  final double line;

  @override
  Widget build(BuildContext context) {
    final borderColor = hasError
        ? context.colors.critical
        : isNext
        ? context.colors.highlight
        : context.colors.border;

    return Container(
      height: PinDisplay.boxHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: line),
      ),
      child: isFilled
          ? Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: context.colors.textPrimary,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }
}