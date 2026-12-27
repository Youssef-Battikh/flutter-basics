import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Small icon button for the dashboard header (back, sign out). It is as high
/// as the header, 40 px.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(icon, size: 20, color: context.colors.textSecondary),
      ),
    );
  }
}