import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/link.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bcsv_flutter_project/presentation/providers/announcement_provider.dart';
import 'package:bcsv_flutter_project/domain/entities/announcement.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/loading_shimmer.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/empty_state.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/error_state.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/glass_card.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/section_header.dart';
import 'package:bcsv_flutter_project/core/utils/endpoint_waiter.dart';
import 'package:bcsv_flutter_project/services/api_endpoint.dart';
import 'package:bcsv_flutter_project/services/background_service.dart';

class AnnouncementPage extends ConsumerStatefulWidget {
  const AnnouncementPage({super.key});

  @override
  ConsumerState<AnnouncementPage> createState() => _AnnouncementPageState();
}

class _AnnouncementPageState extends ConsumerState<AnnouncementPage> {
  bool _contentExpanded = false;
  final Set<int> _expandedPastCards = {};

  static const int _visibleLineCount = 3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(announcementNotifierProvider.notifier)
          .loadAnnouncements(forceRefresh: false);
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
          .read(announcementNotifierProvider.notifier)
          .loadAnnouncements(forceRefresh: true);
    }
  }

  Future<void> _refreshData() async {
    if (!ApiEndpoint().isInitialized) {
      await ApiEndpoint().initializeEndpoints();
      await EndpointWaiter.waitForEndpoints(
          maxWait: const Duration(seconds: 5));
    }
    await ref.read(announcementNotifierProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(announcementNotifierProvider);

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
          l10n.announcement,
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
                  title: l10n.networkErrorMessage,
                  message: state.errorMessage,
                  errorType: ErrorType.unknown,
                  onRetry: _refreshData,
                  retryLabel: l10n.tryAgain,
                )
              : state.isEmpty
                  ? EmptyState(
                      icon: Icons.campaign_outlined,
                      title: l10n.announcement,
                      message: 'No announcements at this time.',
                      actionLabel: l10n.tryAgain,
                      onAction: _refreshData,
                    )
                  : _buildContent(theme, l10n, state),
    );
  }

  Widget _buildContent(
      ThemeData theme, AppLocalizations l10n, AnnouncementState state) {
    final announcements =
        state.announcements.where((a) => a.hasContent).toList();
    if (announcements.isEmpty) {
      return EmptyState(
        icon: Icons.campaign_outlined,
        title: l10n.announcement,
        message: 'No announcements at this time.',
        actionLabel: l10n.tryAgain,
        onAction: _refreshData,
      );
    }

    final current = announcements.first;
    final past = announcements.length > 1 ? announcements.sublist(1) : <AnnouncementEntity>[];

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // This week emphasis card
          _buildCurrentCard(theme, l10n, current)
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.1),
          const SizedBox(height: 12),

          // Announcement content section
          _buildAnnouncementContentSection(theme, l10n, current)
              .animate()
              .fadeIn(delay: 200.ms, duration: 400.ms)
              .slideY(begin: 0.1),

          // Offering section (if available)
          if (current.offering.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildOfferingSection(theme, l10n, current)
                .animate()
                .fadeIn(delay: 300.ms, duration: 400.ms)
                .slideY(begin: 0.1),
          ],

          // PDF button (if available)
          if (current.hasPdfAttachment) ...[
            const SizedBox(height: 12),
            _buildPdfButton(current.fileUrl, theme)
                .animate()
                .fadeIn(delay: 400.ms, duration: 400.ms),
          ],

          // Past bulletins section
          if (past.isNotEmpty) ...[
            const SizedBox(height: 20),
            SectionHeader(title: l10n.announcementPastSection),
            ...past.asMap().entries.map((entry) {
              return _buildPastCard(theme, l10n, entry.value, entry.key)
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

  Widget _buildCurrentCard(
      ThemeData theme, AppLocalizations l10n, AnnouncementEntity current) {
    final dateDisplay = _formatDate(current.date);

    return GlassCard(
      borderRadius: BorderRadius.circular(20),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date header with "이번 주" badge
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
                Icon(Icons.calendar_today_rounded,
                    size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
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
                    l10n.servingTabThisWeek,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Preacher and prayer rows
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildInfoRow(theme, Icons.person_outline_rounded,
                    l10n.announcementPreacherLabel, current.preacher),
                const SizedBox(height: 10),
                _buildInfoRow(theme, Icons.mic_outlined,
                    l10n.announcementPrayerLabel, current.prayer),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
      ThemeData theme, IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest
            .withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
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
                  value.isEmpty ? 'N/A' : value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnnouncementContentSection(
      ThemeData theme, AppLocalizations l10n, AnnouncementEntity current) {
    final lines = _parseAnnouncementLines(current.announcement);
    final hasMore = lines.length > _visibleLineCount;
    final visibleLines =
        _contentExpanded ? lines : lines.take(_visibleLineCount).toList();

    return GlassCard(
      borderRadius: BorderRadius.circular(16),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Row(
            children: [
              Icon(Icons.list_alt_rounded,
                  size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                l10n.announcementContent,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Content lines
          ...visibleLines.map((line) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        )),
                    Expanded(
                      child: SelectableText(
                        line,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
          // Show more button
          if (hasMore)
            GestureDetector(
              onTap: () =>
                  setState(() => _contentExpanded = !_contentExpanded),
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _contentExpanded
                          ? l10n.announcementShowMore
                          : '${l10n.announcementShowMore} (${lines.length - _visibleLineCount}개 더보기)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: _contentExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOfferingSection(
      ThemeData theme, AppLocalizations l10n, AnnouncementEntity current) {
    return GlassCard(
      borderRadius: BorderRadius.circular(16),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.favorite_outline_rounded,
                size: 18, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Text(
            '${l10n.offering}:',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              current.offering,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPdfButton(String url, ThemeData theme) {
    return Link(
      target: LinkTarget.blank,
      uri: Uri.parse(url),
      builder: (context, followLink) => SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: followLink,
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          icon: const Icon(Icons.picture_as_pdf_rounded, size: 20),
          label: Text(
            'Open PDF',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPastCard(ThemeData theme, AppLocalizations l10n,
      AnnouncementEntity announcement, int index) {
    final dateDisplay = _formatDate(announcement.date);
    final isExpanded = _expandedPastCards.contains(index);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        borderRadius: BorderRadius.circular(14),
        padding: EdgeInsets.zero,
        child: InkWell(
          onTap: () {
            setState(() {
              if (isExpanded) {
                _expandedPastCards.remove(index);
              } else {
                _expandedPastCards.add(index);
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
                          Text(
                            dateDisplay,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          if (!isExpanded) ...[
                            const SizedBox(height: 4),
                            Text(
                              '${l10n.announcementPreacherLabel} ${announcement.preacher}',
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
                  secondChild: _buildPastCardExpanded(
                      theme, l10n, announcement),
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

  Widget _buildPastCardExpanded(ThemeData theme, AppLocalizations l10n,
      AnnouncementEntity announcement) {
    final lines = _parseAnnouncementLines(announcement.announcement);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(theme, Icons.person_outline_rounded,
              l10n.announcementPreacherLabel, announcement.preacher),
          const SizedBox(height: 8),
          _buildInfoRow(theme, Icons.mic_outlined,
              l10n.announcementPrayerLabel, announcement.prayer),
          if (lines.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.list_alt_rounded,
                          size: 16, color: theme.colorScheme.primary),
                      const SizedBox(width: 6),
                      Text(
                        l10n.announcementContent,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...lines.map((line) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '• $line',
                          style: theme.textTheme.bodySmall?.copyWith(
                            height: 1.4,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      )),
                ],
              ),
            ),
          ],
          if (announcement.offering.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.favorite_outline_rounded,
                      size: 16, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    '${l10n.offering}:',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      announcement.offering,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (announcement.hasPdfAttachment) ...[
            const SizedBox(height: 8),
            _buildPdfButton(announcement.fileUrl, theme),
          ],
        ],
      ),
    );
  }

  List<String> _parseAnnouncementLines(String content) {
    if (content.isEmpty) return [];
    return content
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map((line) {
      if (line.startsWith('•') || line.startsWith('-') || line.startsWith('*')) {
        return line.substring(1).trim();
      }
      return line;
    }).toList();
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
}
