import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'header_icon_button.dart';
import 'logout_button.dart';
import 'theme_toggle_button.dart';

/// Header of the home and performance pages:
/// [back] title ......... [theme] [sign out]
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.actions = const [],
  });

  final String title;

  /// Shows a back arrow before the title when not null.
  final VoidCallback? onBack;

  /// Extra buttons before the theme button.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final onBack = this.onBack;

    return SizedBox(
      height: 40,
      child: Row(
        children: [
          if (onBack != null) ...[
            HeaderIconButton(
              icon: Icons.arrow_back,
              tooltip: 'Back',
              onPressed: onBack,
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: context.colors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ...actions,
          const ThemeToggleButton(),
          const LogoutButton(),
        ],
      ),
    );
  }
}