import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_routes.dart';
import 'theme.dart';
import 'widgets/page_header.dart';
import 'widgets/tap_card.dart';
import 'widgets/weather_card.dart';

/// First page after signing in: the weather and the way to the two
/// dashboards.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const double maxContentWidth = 640;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              const PageHeader(title: 'Home'),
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
                          _Destination(
                            icon: Icons.dns_outlined,
                            title: 'Servers',
                            subtitle: 'Simulated servers, alerts and graphs',
                            onTap: () => context.go(AppRoutes.servers),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _Destination(
                            icon: Icons.speed,
                            title: 'Phone performance',
                            subtitle: 'Live graphs of this device',
                            onTap: () => context.go(AppRoutes.performance),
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
      child: Row(
        children: [
          Icon(icon, size: 32, color: colors.highlight),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: TextStyle(color: colors.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: colors.textSecondary),
        ],
      ),
    );
  }
}