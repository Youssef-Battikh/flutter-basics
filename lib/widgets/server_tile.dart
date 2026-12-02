import 'package:material_ui/material_ui.dart';

import '../models/server.dart';
import '../theme.dart';
import 'status_indicator.dart';
import 'usage_bar.dart';

/// One row of the server list:
/// [status light] [name .......] [CPU bar] [CPU %]
class ServerTile extends StatelessWidget {
  const ServerTile({super.key, required this.server});

  final Server server;

  static const double height = 44;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.md),
          StatusIndicator(level: server.status),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              server.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
            ),
          ),
          UsageBar(value: server.cpu),
          const SizedBox(width: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 40),
            child: Text(
              '${(server.cpu * 100).round()}%',
              textAlign: TextAlign.right,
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