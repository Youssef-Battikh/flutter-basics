import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Bar under the dashboard header while the API cannot be reached:
///
/// [cloud icon] Offline - local data  saved at 22:48:03 · Server unreachable
///
/// A Row inside a fixed-height box. The most important words come first, so
/// on a narrow phone only the end of the line (the reason) is cut.
class LocalDataBanner extends StatelessWidget {
  const LocalDataBanner({super.key, required this.savedAt, this.reason});

  /// When the data on screen was received from the API.
  final DateTime? savedAt;

  /// Why the last request failed.
  final String? reason;

  static const double height = 40;

  /// The warning color at 12 % opacity.
  static const Color _background = Color(0x1FD29922);

  @override
  Widget build(BuildContext context) {
    final line = snapToPixels(context, 1);
    final savedAt = this.savedAt;
    final reason = this.reason;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.warning, width: line),
      ),
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.md),
          const Icon(Icons.cloud_off, size: 18, color: AppColors.warning),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(
                    text: 'Offline - local data',
                    style: TextStyle(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (savedAt != null)
                    TextSpan(text: '  saved at ${formatSavedAt(savedAt)}'),
                  if (reason != null) TextSpan(text: ' · $reason'),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
        ],
      ),
    );
  }
}

/// "22:48:03" for today, "01/12 22:48" for an older day.
String formatSavedAt(DateTime time) {
  String two(int value) => value.toString().padLeft(2, '0');

  final now = DateTime.now();
  final today =
      time.year == now.year && time.month == now.month && time.day == now.day;
  if (today) {
    return '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
  }
  return '${two(time.day)}/${two(time.month)} '
      '${two(time.hour)}:${two(time.minute)}';
}