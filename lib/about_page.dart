import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'theme.dart';
import 'widgets/header_icon_button.dart';

/// Opened from the home page with `Navigator.push`, closed with `pop`. The
/// user name is passed in by the page that opens it.
class AboutPage extends StatefulWidget {
  const AboutPage({super.key, required this.username});

  final String username;

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  /// Read once; the version comes from pubspec.yaml.
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    final primary = TextStyle(color: context.colors.textPrimary, fontSize: 16);
    final secondary = TextStyle(
      color: context.colors.textSecondary,
      fontSize: 14,
    );

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  HeaderIconButton(
                    icon: Icons.arrow_back,
                    tooltip: 'Back',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'About',
                    style: TextStyle(
                      color: context.colors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Server Dashboard', style: primary),
              const SizedBox(height: AppSpacing.xs),
              FutureBuilder<PackageInfo>(
                future: _info,
                builder: (context, snapshot) {
                  final info = snapshot.data;
                  return Text(
                    info == null
                        ? 'Version ...'
                        : 'Version ${info.version} (build ${info.buildNumber})',
                    style: secondary,
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Signed in as ${widget.username}', style: secondary),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Weather data: Open-Meteo (open-meteo.com)\n'
                'Location data: GeoNames (geonames.org)',
                style: secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}