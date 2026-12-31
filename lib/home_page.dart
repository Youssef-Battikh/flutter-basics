import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'about_page.dart';
import 'app_routes.dart';
import 'providers/auth_provider.dart';
import 'theme.dart';
import 'widgets/header_icon_button.dart';
import 'widgets/page_header.dart';
import 'widgets/tap_card.dart';
import 'widgets/weather_card.dart';

/// First page after signing in: the weather and the way to the two
/// dashboards.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const double maxContentWidth = 640;

  /// Height of the two link cards, enough for large system fonts.
  static const double linkHeight = 184;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final username = ref.watch(authProvider).username ?? '';

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              PageHeader(
                title: 'Home',
                actions: [
                  HeaderIconButton(
                    icon: Icons.info_outline,
                    tooltip: 'About',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => AboutPage(username: username),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: maxContentWidth,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const WeatherCard(),
                          const SizedBox(height: AppSpacing.md),
                          GridView(
                            shrinkWrap: true,
                            // The page scrolls, not the grid.
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: AppSpacing.md,
                                  mainAxisExtent: linkHeight,
                                ),
                            children: [
                              _Destination(
                                icon: Icons.dns_outlined,
                                title: 'Servers',
                                subtitle: 'Alerts and graphs',
                                onTap: () => context.go(AppRoutes.servers),
                              ),
                              _Destination(
                                icon: Icons.speed,
                                title: 'Phone performance',
                                subtitle: 'Live graphs',
                                onTap: () => context.go(AppRoutes.performance),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return TapCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: colors.highlight),
          const SizedBox(height: AppSpacing.sm),
          Text(
            title,
            maxLines: 2,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            maxLines: 2,
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}