import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'theme_toggle_button.dart';

/// Page frame shared by the login and PIN screens.
///
/// Structure: Scaffold > centered scrollable area > card. The card is a Stack
/// holding the content Column and a thin accent bar along the left edge, like
/// DashCard. On a phone the card fills the width; on a tablet or PC it stops
/// at [maxCardWidth] and stays centered. The scroll area only matters when the
/// keyboard hides part of the card.
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  static const double maxCardWidth = 440;
  static const double accentWidth = 4;

  @override
  Widget build(BuildContext context) {
    final line = snapToPixels(context, 1);
    final accent = snapToPixels(context, accentWidth);

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxCardWidth),
              child: Container(
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.colors.border, width: line),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // The right padding keeps the title clear of the
                          // theme button.
                          Padding(
                            padding: const EdgeInsets.only(right: 40),
                            child: Text(
                              title,
                              style: TextStyle(
                                color: context.colors.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            subtitle,
                            style: TextStyle(
                              color: context.colors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          child,
                        ],
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: accent,
                      child: ColoredBox(color: context.colors.accent),
                    ),
                    const Positioned(
                      top: AppSpacing.md,
                      right: AppSpacing.md,
                      // Lets the tap ripple show on top of the card.
                      child: Material(
                        type: MaterialType.transparency,
                        child: ThemeToggleButton(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}