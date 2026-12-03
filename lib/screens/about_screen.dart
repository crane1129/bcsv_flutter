import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:bcsv_flutter_project/utilities/package_information.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/glass_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new,
              color: theme.colorScheme.onSurface, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n.appInformation,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          const SizedBox(height: 24),
          _buildHero(theme, l10n),
          const SizedBox(height: 28),
          _buildInfoCard(theme, l10n),
          const SizedBox(height: 28),
          _buildFooter(theme),
          const SizedBox(height: 16),
          _buildUpdateButton(context, theme, l10n),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildHero(ThemeData theme, AppLocalizations l10n) {
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: Colors.transparent,
          backgroundImage: const AssetImage('assets/images/app.png'),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.bridgeway,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.baptistChurch,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildInfoCard(ThemeData theme, AppLocalizations l10n) {
    final info = PackageInformation.packageInfo;

    return GlassCard(
      borderRadius: BorderRadius.circular(14),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Column(
        children: [
          _buildInfoRow(theme, l10n.aboutAppNameLabel, info.appName),
          _buildDivider(theme),
          _buildInfoRow(theme, l10n.aboutPackageLabel, info.packageName),
          _buildDivider(theme),
          _buildInfoRow(theme, l10n.aboutVersionLabel, info.version),
          _buildDivider(theme),
          _buildInfoRow(theme, l10n.aboutBuildLabel, info.buildNumber),
          _buildDivider(theme),
          _buildInfoRow(
              theme, l10n.aboutDeveloperLabel, 'Haksoo Kim'),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms);
  }

  Widget _buildInfoRow(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value.isEmpty ? '-' : value,
              style: theme.textTheme.bodyMedium?.copyWith(
                color:
                    theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(ThemeData theme) {
    return Divider(
      height: 1,
      color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
    );
  }

  Widget _buildFooter(ThemeData theme) {
    final year = DateTime.now().year;

    return Column(
      children: [
        Text(
          '© $year Bridgeway Baptist Church',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          '2490 Middlefield. Palo Alto, CA 94301',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildUpdateButton(
      BuildContext context, ThemeData theme, AppLocalizations l10n) {
    return Center(
      child: OutlinedButton(
        onPressed: () async {
              final url = Platform.isAndroid
                  ? 'https://play.google.com/store/apps/details?id=com.bcsv.mobile'
                  : 'https://apps.apple.com/us/app/bridgeway-palo-alto/id1479258458';
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
        style: OutlinedButton.styleFrom(
          foregroundColor: theme.colorScheme.primary,
          side: BorderSide(
            color: theme.colorScheme.primary.withValues(alpha: 0.3),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
        child: Text(l10n.aboutCheckUpdate),
      ),
    );
  }
}
