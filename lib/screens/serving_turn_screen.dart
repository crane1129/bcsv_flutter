import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bcsv_flutter_project/presentation/providers/serving_turn_provider.dart';
import 'package:bcsv_flutter_project/presentation/providers/user_name_provider.dart';
import 'package:bcsv_flutter_project/domain/entities/serving_turn.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/loading_shimmer.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/empty_state.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/error_state.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/glass_card.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/section_header.dart';
import 'package:bcsv_flutter_project/core/utils/endpoint_waiter.dart';
import 'package:bcsv_flutter_project/services/api_endpoint.dart';
import 'package:bcsv_flutter_project/services/background_service.dart';

class ServingTurnPage extends ConsumerStatefulWidget {
  const ServingTurnPage({super.key});

  @override
  ConsumerState<ServingTurnPage> createState() => _ServingTurnPageState();
}

class _ServingTurnPageState extends ConsumerState<ServingTurnPage> {
  final Set<int> _expandedCards = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(servingTurnNotifierProvider.notifier)
          .loadServingTurns(forceRefresh: false);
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
          .read(servingTurnNotifierProvider.notifier)
          .loadServingTurns(forceRefresh: true);
    }
  }

  Future<void> _refreshData() async {
    if (!ApiEndpoint().isInitialized) {
      await ApiEndpoint().initializeEndpoints();
      await EndpointWaiter.waitForEndpoints(
          maxWait: const Duration(seconds: 5));
    }
    await ref.read(servingTurnNotifierProvider.notifier).refresh();
  }

  ({
    ServingTurnEntity? current,
    List<ServingTurnEntity> upcoming,
  }) _categorizeServingTurns(
      List<ServingTurnEntity> turns, ServingTurnEntity? currentTurn) {
    if (turns.isEmpty || currentTurn == null) {
      return (current: currentTurn, upcoming: <ServingTurnEntity>[]);
    }

    final currentIndex = turns.indexOf(currentTurn);
    if (currentIndex == -1) {
      return (current: currentTurn, upcoming: <ServingTurnEntity>[]);
    }

    final upcoming = currentIndex + 1 < turns.length
        ? turns.sublist(currentIndex + 1)
        : <ServingTurnEntity>[];

    return (current: currentTurn, upcoming: upcoming);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final servingTurnState = ref.watch(servingTurnNotifierProvider);
    final userName = ref.watch(userNameProvider);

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
          l10n.servingTurn,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        centerTitle: false,
      ),
      body: servingTurnState.isLoading
          ? const LoadingIndicator(style: LoadingStyle.spinner, size: 50.0)
          : servingTurnState.hasError
              ? ErrorState(
                  title: 'Failed to load serving turns',
                  message: servingTurnState.errorMessage,
                  errorType: ErrorType.unknown,
                  onRetry: _refreshData,
                  retryLabel: l10n.tryAgain,
                )
              : servingTurnState.isEmpty
                  ? EmptyState(
                      icon: Icons.event_available_outlined,
                      title: l10n.servingTurn,
                      message: l10n.servingNoThisWeek,
                      actionLabel: l10n.tryAgain,
                      onAction: _refreshData,
                    )
                  : _buildContent(theme, l10n, servingTurnState, userName),
    );
  }

  Widget _buildContent(ThemeData theme, AppLocalizations l10n,
      ServingTurnState state, String? userName) {
    final categories =
        _categorizeServingTurns(state.servingTurns, state.currentTurn);

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // This week emphasis card
          if (categories.current != null)
            _buildCurrentWeekCard(theme, l10n, categories.current!, userName)
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.1),

          // Upcoming section
          if (categories.upcoming.isNotEmpty) ...[
            const SizedBox(height: 20),
            SectionHeader(title: l10n.servingTabUpcoming),
            ...categories.upcoming.asMap().entries.map((entry) {
              return _buildExpandableCard(
                      theme, l10n, entry.value, entry.key, userName)
                  .animate()
                  .fadeIn(delay: (400 + entry.key * 60).ms)
                  .slideX(begin: 0.1);
            }),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildCurrentWeekCard(ThemeData theme, AppLocalizations l10n,
      ServingTurnEntity turn, String? userName) {
    final dateDisplay = _formatDate(turn.date);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final turnDate = DateTime.tryParse(turn.date);
    final isPastSunday = turnDate != null && today.isAfter(turnDate);
    final badgeLabel = isPastSunday ? l10n.servingTabCurrent : l10n.servingTabThisWeek;

    return GlassCard(
      borderRadius: BorderRadius.circular(20),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color:
                  theme.colorScheme.primaryContainer.withValues(alpha: 0.15),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    dateDisplay,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badgeLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: _buildDutyRows(theme, l10n, turn, userName),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDutyRows(ThemeData theme, AppLocalizations l10n,
      ServingTurnEntity turn, String? userName) {
    final rows = <Widget>[];

    if (turn.prayer.isNotEmpty) {
      rows.add(_buildDutyRow(
          theme, l10n, Icons.mic_outlined, l10n.prayer, turn.prayer, userName));
    }
    if (turn.food.isNotEmpty) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 12));
      rows.add(_buildDutyRow(theme, l10n, Icons.restaurant_rounded,
          l10n.foodPrep, turn.food, userName));
    }
    if (turn.prayerDate.isNotEmpty || turn.babysitter.isNotEmpty) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 12));
      final wednesdayContent = [turn.prayerDate, turn.babysitter]
          .where((s) => s.isNotEmpty)
          .join('\n');
      rows.add(_buildDutyRow(theme, l10n, Icons.church_outlined,
          l10n.wednesday_worship, wednesdayContent, userName));
    }

    return rows;
  }

  Widget _buildDutyRow(ThemeData theme, AppLocalizations l10n, IconData icon,
      String label, String person, String? userName) {
    final isMyTurn = userName != null && _nameMatchesField(userName, person);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isMyTurn
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.2)
            : theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: isMyTurn
            ? Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.3))
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color:
                        theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  person,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          if (isMyTurn)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                l10n.servingMyTurnBadge,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildExpandableCard(ThemeData theme, AppLocalizations l10n,
      ServingTurnEntity turn, int index, String? userName) {
    final dateDisplay = _formatDate(turn.date);
    final summary = _buildSummary(l10n, turn);
    final isMyTurn = userName != null && _hasMyDuty(userName, turn);
    final isExpanded = _expandedCards.contains(index);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        borderRadius: BorderRadius.circular(14),
        padding: EdgeInsets.zero,
        child: InkWell(
          onTap: () {
            setState(() {
              if (isExpanded) {
                _expandedCards.remove(index);
              } else {
                _expandedCards.add(index);
              }
            });
          },
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  dateDisplay,
                                  style:
                                      theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isMyTurn) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    l10n.servingMyTurnBadge,
                                    style: theme.textTheme.labelSmall
                                        ?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (!isExpanded) ...[
                            const SizedBox(height: 4),
                            Text(
                              summary,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.55),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: isExpanded ? 0.25 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.chevron_right,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.3),
                        size: 20,
                      ),
                    ),
                  ],
                ),
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Column(
                      children:
                          _buildDutyRows(theme, l10n, turn, userName),
                    ),
                  ),
                  crossFadeState: isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 200),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(String date) {
    try {
      final cleanDate = date.split(' ').first;
      final dt = DateTime.parse(cleanDate);
      const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} (${weekdays[dt.weekday - 1]})';
    } catch (_) {
      return date;
    }
  }

  String _buildSummary(AppLocalizations l10n, ServingTurnEntity turn) {
    final parts = <String>[];
    if (turn.prayer.isNotEmpty) parts.add('${l10n.prayer} ${turn.prayer}');
    if (turn.food.isNotEmpty) parts.add('${l10n.foodPrep} ${turn.food}');
    return parts.join(' · ');
  }

  bool _nameMatchesField(String userName, String field) {
    if (field.isEmpty) return false;
    for (final part in field.split(',')) {
      final trimmed = part.trim();
      if (trimmed == userName) return true;
      final parenMatch = RegExp(r'\(([^)]+)\)').firstMatch(trimmed);
      if (parenMatch != null && parenMatch.group(1)!.trim() == userName) {
        return true;
      }
    }
    return false;
  }

  bool _hasMyDuty(String userName, ServingTurnEntity turn) {
    return _nameMatchesField(userName, turn.prayer) ||
        _nameMatchesField(userName, turn.food) ||
        _nameMatchesField(userName, turn.joycorner) ||
        _nameMatchesField(userName, turn.babysitter);
  }
}
