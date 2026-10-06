import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:bcsv_flutter_project/domain/entities/daily_bible.dart';
import 'package:bcsv_flutter_project/presentation/providers/daily_bible_provider.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/loading_shimmer.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/empty_state.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/error_state.dart';
import 'package:bcsv_flutter_project/core/utils/endpoint_waiter.dart';
import 'package:bcsv_flutter_project/services/api_endpoint.dart';
import 'package:bcsv_flutter_project/services/background_service.dart';

class DailyBibleTextScreen extends ConsumerStatefulWidget {
  const DailyBibleTextScreen({super.key});

  @override
  ConsumerState<DailyBibleTextScreen> createState() =>
      _DailyBibleTextScreenState();
}

class _DailyBibleTextScreenState extends ConsumerState<DailyBibleTextScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(dailyBibleNotifierProvider.notifier)
          .loadToday(forceRefresh: false);
      _refreshWhenEndpointsReady();
    });
  }

  Future<void> _refreshWhenEndpointsReady() async {
    if (!BackgroundService().isInitialized && !BackgroundService().isLoading) {
      BackgroundService().initializeInBackground();
    }
    if (!ApiEndpoint().isInitialized) {
      await ApiEndpoint().initializeEndpoints();
    }
    final endpointsReady = await EndpointWaiter.waitForEndpoints();
    if (endpointsReady && mounted) {
      ref
          .read(dailyBibleNotifierProvider.notifier)
          .loadToday(forceRefresh: true);
    }
  }

  Future<void> _refreshData() async {
    await ref.read(dailyBibleNotifierProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(dailyBibleNotifierProvider);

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
          l10n.dailyBible,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        centerTitle: false,
      ),
      body: state.isLoading
          ? const LoadingIndicator(style: LoadingStyle.spinner, size: 50.0)
          : state.hasError
              ? ErrorState(
                  title: l10n.dailyBible,
                  message: state.errorMessage,
                  errorType: ErrorType.unknown,
                  onRetry: _refreshData,
                  retryLabel: l10n.tryAgain,
                )
              : state.isEmpty
                  ? EmptyState(
                      icon: Icons.menu_book_outlined,
                      title: l10n.dailyBible,
                      message: l10n.dailyBibleNoContent,
                      actionLabel: l10n.tryAgain,
                      onAction: _refreshData,
                    )
                  : _buildContent(theme, l10n, state),
    );
  }

  Widget _buildContent(
      ThemeData theme, AppLocalizations l10n, DailyBibleState state) {
    final dailyBible = state.dailyBible;
    if (dailyBible == null) return const SizedBox();

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _buildDateNavigation(theme, state),
          if (state.isToday)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline,
                      size: 14,
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.45)),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      l10n.dailyBibleTodayInfo,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.45),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          _buildReferenceRow(theme, dailyBible.title),
          const SizedBox(height: 16),
          Divider(
              color:
                  theme.colorScheme.onSurface.withValues(alpha: 0.08)),
          const SizedBox(height: 16),
          ...dailyBible.verses.asMap().entries.map((entry) {
            return _buildVerseRow(
                    theme, entry.value, state.fontSize, entry.key)
                .animate()
                .fadeIn(delay: (entry.key * 60).ms);
          }),
          const SizedBox(height: 16),
          Divider(
              color:
                  theme.colorScheme.onSurface.withValues(alpha: 0.08)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline,
                    size: 14,
                    color: theme.colorScheme.onSurface
                        .withValues(alpha: 0.4)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.dailyBibleFooterNote,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.4),
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDateNavigation(ThemeData theme, DailyBibleState state) {
    final dateText = _formatNavigationDate(state.currentDate);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(Icons.chevron_left,
              color: theme.colorScheme.onSurface, size: 28),
          onPressed: () {
            ref.read(dailyBibleNotifierProvider.notifier).goToPreviousDay();
          },
        ),
        Text(
          dateText,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        IconButton(
          icon: Icon(Icons.chevron_right,
              color: state.isToday
                  ? theme.colorScheme.onSurface.withValues(alpha: 0.25)
                  : theme.colorScheme.onSurface,
              size: 28),
          onPressed: state.isToday
              ? null
              : () {
                  ref
                      .read(dailyBibleNotifierProvider.notifier)
                      .goToNextDay();
                },
        ),
      ],
    );
  }

  Widget _buildReferenceRow(ThemeData theme, String reference) {
    return Row(
      children: [
        Expanded(
          child: Text(
            reference,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color:
                  theme.colorScheme.onSurface.withValues(alpha: 0.15),
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () {
                  ref
                      .read(dailyBibleNotifierProvider.notifier)
                      .decreaseFontSize();
                },
                borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(8)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  child: Text(
                    '가-',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 20,
                color: theme.colorScheme.onSurface
                    .withValues(alpha: 0.15),
              ),
              InkWell(
                onTap: () {
                  ref
                      .read(dailyBibleNotifierProvider.notifier)
                      .increaseFontSize();
                },
                borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(8)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  child: Text(
                    '가+',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVerseRow(ThemeData theme, DailyBibleVerseEntity verse,
      double fontSize, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                verse.verse,
                style: TextStyle(
                  color: theme.colorScheme.onPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SelectableText(
              verse.content,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: fontSize,
                height: 1.7,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatNavigationDate(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
      return '${dt.year}-${_pad(dt.month)}-${_pad(dt.day)} (${weekdays[dt.weekday - 1]})';
    } catch (_) {
      return dateStr;
    }
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}
