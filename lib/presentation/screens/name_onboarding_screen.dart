import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:bcsv_flutter_project/presentation/providers/user_name_provider.dart';
import 'package:bcsv_flutter_project/presentation/providers/serving_turn_provider.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/glass_card.dart';
import 'package:bcsv_flutter_project/presentation/shared/theme/app_spacing.dart';

class NameOnboardingScreen extends ConsumerStatefulWidget {
  const NameOnboardingScreen({super.key});

  @override
  ConsumerState<NameOnboardingScreen> createState() =>
      _NameOnboardingScreenState();
}

class _NameOnboardingScreenState extends ConsumerState<NameOnboardingScreen> {
  final _searchController = TextEditingController();
  final _manualController = TextEditingController();
  String? _selectedName;
  String _searchQuery = '';
  bool _showManualInput = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(servingTurnNotifierProvider.notifier)
          .loadServingTurns(forceRefresh: false);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _manualController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final servingState = ref.watch(servingTurnNotifierProvider);

    final allNames =
        extractNamesFromServingTurns(servingState.servingTurns);
    final filteredNames = _searchQuery.isEmpty
        ? allNames
        : allNames
            .where(
                (n) => n.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.surface,
              theme.colorScheme.surface.withValues(alpha: 0.95),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.xxxl),
                Icon(
                  Icons.person_outline,
                  size: 48,
                  color: theme.colorScheme.primary,
                ).animate().fadeIn(duration: 600.ms).scale(
                    begin: const Offset(0.5, 0.5)),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.onboardingTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ).animate().fadeIn(delay: 200.ms),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.onboardingSubtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color:
                        theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ).animate().fadeIn(delay: 300.ms),
                const SizedBox(height: AppSpacing.xl),
                if (!_showManualInput) ...[
                  // Search field
                  GlassCard(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: l10n.onboardingSearchHint,
                        prefixIcon: Icon(Icons.search,
                            color: theme.colorScheme.primary),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                      ),
                      onChanged: (v) => setState(() => _searchQuery = v),
                    ),
                  ).animate().fadeIn(delay: 400.ms),
                  const SizedBox(height: AppSpacing.sm),
                  // Name list
                  Expanded(
                    child: servingState.isLoading
                        ? Center(
                            child: CircularProgressIndicator(
                                color: theme.colorScheme.primary))
                        : filteredNames.isEmpty
                            ? Center(
                                child: Text(
                                  l10n.onboardingNoMatch,
                                  style:
                                      theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: filteredNames.length,
                                itemBuilder: (context, index) {
                                  final name = filteredNames[index];
                                  final isSelected =
                                      _selectedName == name;
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: AppSpacing.xxs),
                                    child: GlassCard(
                                      child: ListTile(
                                        title: Text(
                                          name,
                                          style: theme.textTheme.bodyLarge
                                              ?.copyWith(
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            color: isSelected
                                                ? theme
                                                    .colorScheme.primary
                                                : theme.colorScheme
                                                    .onSurface,
                                          ),
                                        ),
                                        trailing: isSelected
                                            ? Icon(
                                                Icons.check_circle,
                                                color: theme
                                                    .colorScheme.primary,
                                              )
                                            : null,
                                        onTap: () => setState(
                                            () => _selectedName = name),
                                      ),
                                    ),
                                  ).animate().fadeIn(
                                      delay: Duration(
                                          milliseconds:
                                              100 + (index * 30)));
                                },
                              ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _showManualInput = true),
                    icon: Icon(Icons.edit_outlined, size: 16,
                        color: theme.colorScheme.primary),
                    label: Text(
                      l10n.onboardingNoMatch,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        decoration: TextDecoration.underline,
                        decorationColor: theme.colorScheme.primary.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ] else ...[
                  // Manual input mode
                  GlassCard(
                    child: TextField(
                      controller: _manualController,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: l10n.onboardingSelectName,
                        prefixIcon: Icon(Icons.edit,
                            color: theme.colorScheme.primary),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                      ),
                      onChanged: (v) => setState(() {}),
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () => setState(() {
                      _showManualInput = false;
                      _manualController.clear();
                    }),
                    child: Text(
                      '← ${l10n.onboardingSelectName}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
                const SizedBox(height: AppSpacing.md),
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(l10n.onboardingSkip),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton(
                        onPressed: _canConfirm
                            ? () async {
                                final name = _showManualInput
                                    ? _manualController.text.trim()
                                    : _selectedName;
                                await ref
                                    .read(userNameProvider.notifier)
                                    .setName(name);
                                if (context.mounted) {
                                  Navigator.of(context).pop();
                                }
                              }
                            : null,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(l10n.onboardingConfirm),
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 500.ms),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool get _canConfirm {
    if (_showManualInput) {
      return _manualController.text.trim().isNotEmpty;
    }
    return _selectedName != null;
  }
}
