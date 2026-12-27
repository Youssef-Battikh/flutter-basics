import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'status_indicator.dart';

/// Base card used by every dashboard section.
///
/// Structure: a Stack holding the content Column (header Row + body) and,
/// when a [status] is given, a thin colored bar along the left edge.
class DashCard extends StatelessWidget {
  const DashCard({
    super.key,
    required this.title,
    required this.child,
    this.status,
  });

  final String title;
  final Widget child;
  final StatusLevel? status;

  static const double headerHeight = 48;
  static const double accentWidth = 4;

  @override
  Widget build(BuildContext context) {
    final status = this.status;
    final line = snapToPixels(context, 1);
    final accent = snapToPixels(context, accentWidth);

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colors.border, width: line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Column(
            children: [
              SizedBox(
                height: headerHeight,
                child: Row(
                  children: [
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: context.colors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (status != null) StatusIndicator(level: status),
                    const SizedBox(width: AppSpacing.md),
                  ],
                ),
              ),
              Container(height: line, color: context.colors.border),
              Expanded(child: child),
            ],
          ),
          if (status != null)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: accent,
              child: ColoredBox(color: status.colorOf(context.colors)),
            ),
        ],
      ),
    );
  }
}