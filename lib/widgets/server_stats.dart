import 'package:material_ui/material_ui.dart';

import '../models/server.dart';
import '../theme.dart';
import 'status_indicator.dart';

/// Body of the server summary card: three equal columns (Row of Expanded),
/// each with a small label above a big value: Status, CPU, GPU.
class ServerStats extends StatelessWidget {
  const ServerStats({super.key, required this.server});

  final Server server;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _Stat(
            label: 'Status',
            value: _statusText(server.status),
            color: server.status.color,
          ),
        ),
        Expanded(
          child: _Stat(
            label: 'CPU',
            value: _percent(server.cpu),
            color: AppColors.cpu,
          ),
        ),
        Expanded(
          child: _Stat(
            label: 'GPU',
            value: _percent(server.gpu),
            color: AppColors.gpu,
          ),
        ),
      ],
    );
  }

  static String _percent(double value) => '${(value * 100).round()}%';

  static String _statusText(StatusLevel level) {
    if (level == StatusLevel.critical) return 'Critical';
    if (level == StatusLevel.warning) return 'Warning';
    return 'Healthy';
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          // Shrinks the value instead of cutting it on narrow phones.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}