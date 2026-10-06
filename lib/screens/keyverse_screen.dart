import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:bcsv_flutter_project/presentation/providers/keyverse_provider.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/loading_shimmer.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/error_state.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/glass_card.dart';

class KeyVerseScreen extends ConsumerStatefulWidget {
  const KeyVerseScreen({super.key});

  @override
  ConsumerState<KeyVerseScreen> createState() => _KeyVerseScreenState();
}

class _KeyVerseScreenState extends ConsumerState<KeyVerseScreen> {
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(keyVerseNotifierProvider.notifier)
          .loadKeyVerse(year: _selectedYear);
    });
  }

  void _onYearChange(int delta) {
    setState(() => _selectedYear += delta);
    ref
        .read(keyVerseNotifierProvider.notifier)
        .loadKeyVerse(year: _selectedYear);
  }

  Future<void> _refresh() async {
    await ref
        .read(keyVerseNotifierProvider.notifier)
        .refresh(year: _selectedYear);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(keyVerseNotifierProvider);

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
          l10n.yearKeyVerse,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        centerTitle: false,
      ),
      body: state.isLoading && !state.hasData
          ? const LoadingIndicator(style: LoadingStyle.spinner, size: 50.0)
          : state.hasError && !state.hasData
              ? ErrorState(
                  title: l10n.yearKeyVerse,
                  message: state.errorMessage,
                  errorType: ErrorType.unknown,
                  onRetry: _refresh,
                  retryLabel: l10n.tryAgain,
                )
              : RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    children: [
                      _buildYearNavigation(theme),
                      const SizedBox(height: 16),
                      if (state.hasData)
                        _buildVerseCard(theme)
                      else if (state.isEmpty)
                        _buildEmptyVerse(theme, l10n),
                      const SizedBox(height: 16),
                      _buildVisionCard(theme, l10n),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
    );
  }

  Widget _buildYearNavigation(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(Icons.chevron_left,
              color: theme.colorScheme.onSurface, size: 24),
          onPressed: () => _onYearChange(-1),
        ),
        Text(
          '$_selectedYear',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        IconButton(
          icon: Icon(Icons.chevron_right,
              color: _selectedYear >= DateTime.now().year
                  ? theme.colorScheme.onSurface.withValues(alpha: 0.25)
                  : theme.colorScheme.onSurface,
              size: 24),
          onPressed: _selectedYear >= DateTime.now().year
              ? null
              : () => _onYearChange(1),
        ),
      ],
    );
  }

  Widget _buildVerseCard(ThemeData theme) {
    final keyVerse = ref.read(keyVerseNotifierProvider).keyVerse!;

    return GlassCard(
      borderRadius: BorderRadius.circular(14),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              keyVerse.chapterVerseRange,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SelectableText(
            keyVerse.verse,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface,
              height: 1.7,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildEmptyVerse(ThemeData theme, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.menu_book_outlined,
                size: 48,
                color:
                    theme.colorScheme.onSurface.withValues(alpha: 0.25)),
            const SizedBox(height: 12),
            Text(
              l10n.keyVerseNoData(_selectedYear),
              style: theme.textTheme.bodyMedium?.copyWith(
                color:
                    theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisionCard(ThemeData theme, AppLocalizations l10n) {
    return GlassCard(
      borderRadius: BorderRadius.circular(14),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color:
                      theme.colorScheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.visibility_outlined,
                    size: 18, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.vision_direction,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.vision_direction_content,
            style: theme.textTheme.bodyMedium?.copyWith(
              color:
                  theme.colorScheme.onSurface.withValues(alpha: 0.75),
              height: 1.7,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms);
  }
}
