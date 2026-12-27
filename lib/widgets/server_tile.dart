import 'package:material_ui/material_ui.dart';

import '../models/server.dart';
import '../theme.dart';
import 'status_indicator.dart';
import 'usage_bar.dart';

/// One row of the server list:
/// [status light] [name .......] [CPU bar] [CPU %]
///
/// Tapping it calls [onTap]. The selected row has a darker background. The
/// Material around the row is there so the tap ripple is drawn on top of the
/// card, not underneath it.
class ServerTile extends StatelessWidget {
  const ServerTile({
    super.key,
    required this.server,
    this.onTap,
    this.isSelected = false,
  });

  final Server server;
  final VoidCallback? onTap;
  final bool isSelected;

  static const double height = 44;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? context.colors.background : const Color(0x00000000),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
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
                  style: TextStyle(
                    color: context.colors.textPrimary,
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
                  style: TextStyle(
                    color: context.colors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}