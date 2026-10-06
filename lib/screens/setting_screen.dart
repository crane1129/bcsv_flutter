import 'package:bcsv_flutter_project/utilities/shared_preference.dart';
import 'package:bcsv_flutter_project/utilities/quick_action_config.dart';
import 'package:bcsv_flutter_project/presentation/providers/quick_action_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:bcsv_flutter_project/presentation/providers/theme_provider.dart';
import 'package:bcsv_flutter_project/presentation/providers/locale_provider.dart';
import 'package:bcsv_flutter_project/presentation/providers/user_name_provider.dart';
import 'package:bcsv_flutter_project/presentation/screens/name_onboarding_screen.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/glass_card.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/section_header.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _isStaffOpinionEnabled = false;
  bool _isStaffMessageEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadStaffModes();
  }

  Future<void> _loadStaffModes() async {
    final opinion = await UserSharedPreferences.isStaffOpinionModeEnabled();
    final message = await UserSharedPreferences.isStaffMessageModeEnabled();
    if (!mounted) return;
    setState(() {
      _isStaffOpinionEnabled = opinion;
      _isStaffMessageEnabled = message;
    });
  }

  Future<void> _promptForPassword({
    required String role,
    required Future<void> Function() onSuccess,
  }) async {
    String password = '';
    bool obscure = true;
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Staff Password'),
          content: TextField(
            obscureText: obscure,
            onChanged: (val) => password = val,
            decoration: InputDecoration(
              labelText: 'Password',
              suffixIcon: IconButton(
                icon: Icon(obscure ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setDialogState(() => obscure = !obscure),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                const hashes = {
                  'opinion':
                      '17595cbb88e5634223b377253be9039189a4d9e496c851e5041c73cc8c7cad27',
                  'message':
                      '08093ad1adfc5a2b2f1a12e5f552343145709bf57ad4d6c7679a5e81f666cb7c',
                };
                final input = sha256.convert(utf8.encode(password)).toString();
                if (input == hashes[role]) {
                  await onSuccess();
                  if (ctx.mounted) Navigator.of(ctx).pop();
                } else {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('Access denied')),
                    );
                  }
                }
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final themeIndex = ref.watch(themeIndexProvider);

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
          l10n.settings,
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
          SectionHeader(title: l10n.settingsMyName),
          const SizedBox(height: 4),
          _buildNameCard(theme, l10n),
          const SizedBox(height: 24),
          SectionHeader(title: l10n.settingsLanguageSection),
          _buildLanguageSegment(theme),
          const SizedBox(height: 24),
          SectionHeader(title: l10n.settingsThemeSection),
          const SizedBox(height: 4),
          _buildThemeCards(theme, l10n, themeIndex),
          const SizedBox(height: 24),
          SectionHeader(title: l10n.settingsQuickActionsSection),
          const SizedBox(height: 4),
          _buildQuickActionSelector(theme, l10n),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(
              l10n.settingsQuickActionsFooter,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 24),
          SectionHeader(title: l10n.settingsStaffSection),
          const SizedBox(height: 4),
          _buildStaffOptions(theme, l10n),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(
              l10n.settingsStaffFooter,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildLanguageSegment(ThemeData theme) {
    final currentLocale = ref.watch(localeProvider);
    final langCode = currentLocale?.languageCode ??
        UserSharedPreferences.getLanguageOption() ??
        'ko';

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'ko', label: Text('한국어')),
            ButtonSegment(value: 'en', label: Text('English')),
          ],
          selected: {langCode == 'en' ? 'en' : 'ko'},
          onSelectionChanged: (selected) async {
            await ref.read(localeNotifierProvider.notifier).setLocale(
                  Locale.fromSubtags(languageCode: selected.first),
                );
          },
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return theme.colorScheme.primary;
              }
              return Colors.transparent;
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return theme.colorScheme.onPrimary;
              }
              return theme.colorScheme.onSurface;
            }),
            side: WidgetStateProperty.all(
              BorderSide(
                  color: theme.colorScheme.primary.withValues(alpha: 0.3)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThemeCards(
      ThemeData theme, AppLocalizations l10n, int themeIndex) {
    final options = [
      (
        index: 0,
        name: l10n.settingsThemeLight,
        desc: l10n.settingsThemeLightDesc
      ),
      (
        index: 1,
        name: l10n.settingsThemeDark,
        desc: l10n.settingsThemeDarkDesc
      ),
      (
        index: 2,
        name: l10n.settingsThemeSepia,
        desc: l10n.settingsThemeSepiaDesc
      ),
    ];

    return GlassCard(
      borderRadius: BorderRadius.circular(16),
      padding: EdgeInsets.zero,
      child: Column(
        children: options.map((t) {
          final isSelected = themeIndex == t.index;
          final isLast = t.index == options.length - 1;
          return _buildThemeOption(
            theme,
            t.name,
            t.desc,
            isSelected,
            () => ref
                .read(themeNotifierProvider.notifier)
                .setThemeByIndex(t.index),
            isLast: isLast,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildThemeOption(
    ThemeData theme,
    String name,
    String desc,
    bool isSelected,
    VoidCallback onTap, {
    bool isLast = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : Border(
                  bottom: BorderSide(
                    color:
                        theme.colorScheme.onSurface.withValues(alpha: 0.08),
                  ),
                ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  'Aa',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle,
                  color: theme.colorScheme.primary, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionSelector(ThemeData theme, AppLocalizations l10n) {
    return GlassCard(
      borderRadius: BorderRadius.circular(16),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (int i = 0; i < allQuickActions.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
              ),
            _buildQuickActionRow(theme, l10n, allQuickActions[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickActionRow(ThemeData theme, AppLocalizations l10n, QuickActionItem item) {
    final selectedActions = ref.watch(quickActionProvider);
    final isSelected = selectedActions.contains(item.type);

    return InkWell(
      onTap: () {
        if (isSelected) return;
        _showReplaceDialog(theme, l10n, item.type);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected
                    ? theme.colorScheme.primary.withValues(alpha: 0.1)
                    : theme.colorScheme.onSurface.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  item.icon,
                  size: 20,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.label(l10n),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? theme.colorScheme.onSurface
                      : theme.colorScheme.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: theme.colorScheme.primary, size: 22)
            else
              Icon(Icons.circle_outlined,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.2), size: 22),
          ],
        ),
      ),
    );
  }

  void _showReplaceDialog(ThemeData theme, AppLocalizations l10n, QuickActionType newType) {
    final selectedActions = ref.read(quickActionProvider);
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.quickActionReplaceTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                ...List.generate(selectedActions.length, (i) {
                  final current = selectedActions[i];
                  final currentItem = getQuickActionItem(current);
                  return ListTile(
                    leading: Icon(currentItem.icon, color: theme.colorScheme.primary),
                    title: Text(
                      currentItem.label(l10n),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      ref.read(quickActionProvider.notifier).replace(i, newType);
                    },
                  );
                }),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStaffOptions(ThemeData theme, AppLocalizations l10n) {
    return GlassCard(
      borderRadius: BorderRadius.circular(16),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildStaffSwitch(
            theme: theme,
            title: l10n.staffOpinionReview,
            subtitle: l10n.staffOpinionReviewSubtitle,
            value: _isStaffOpinionEnabled,
            onChanged: (val) {
              if (val) {
                _promptForPassword(
                  role: 'opinion',
                  onSuccess: () async {
                    await UserSharedPreferences.setStaffOpinionMode(true);
                    setState(() => _isStaffOpinionEnabled = true);
                  },
                );
              } else {
                UserSharedPreferences.setStaffOpinionMode(false);
                setState(() => _isStaffOpinionEnabled = false);
              }
            },
          ),
          Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.08)),
          _buildStaffSwitch(
            theme: theme,
            title: l10n.staffMessageManagement,
            subtitle: l10n.staffMessageManagementSubtitle,
            value: _isStaffMessageEnabled,
            onChanged: (val) {
              if (val) {
                _promptForPassword(
                  role: 'message',
                  onSuccess: () async {
                    await UserSharedPreferences.setStaffMessageMode(true);
                    setState(() => _isStaffMessageEnabled = true);
                  },
                );
              } else {
                UserSharedPreferences.setStaffMessageMode(false);
                setState(() => _isStaffMessageEnabled = false);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNameCard(ThemeData theme, AppLocalizations l10n) {
    final userName = ref.watch(userNameProvider);

    return GlassCard(
      borderRadius: BorderRadius.circular(16),
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NameOnboardingScreen()),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(Icons.person_outline,
                      size: 20, color: theme.colorScheme.primary),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName ?? l10n.settingsMyNameNotSet,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: userName != null
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurface
                                .withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right,
                  size: 20,
                  color:
                      theme.colorScheme.onSurface.withValues(alpha: 0.3)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStaffSwitch({
    required ThemeData theme,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(
        title,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
        ),
      ),
      value: value,
      onChanged: onChanged,
      activeTrackColor: theme.colorScheme.primary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
