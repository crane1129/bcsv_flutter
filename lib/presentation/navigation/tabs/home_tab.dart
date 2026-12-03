import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:upgrader/upgrader.dart';
import 'package:bcsv_flutter_project/screens/announcement_screen.dart';
import 'package:bcsv_flutter_project/screens/serving_turn_screen.dart';
import 'package:bcsv_flutter_project/screens/message_list.dart';
import 'package:bcsv_flutter_project/screens/offering_screen.dart';
import 'package:bcsv_flutter_project/screens/daily_bible_text_screen.dart';
import 'package:bcsv_flutter_project/screens/sunday_bible_text_screen.dart';
import 'package:bcsv_flutter_project/screens/bible_search_screen.dart';
import 'package:bcsv_flutter_project/screens/bible_keyword_search_screen.dart';
import 'package:bcsv_flutter_project/screens/submit_opinion_screen.dart';
import 'package:bcsv_flutter_project/screens/keyverse_screen.dart';
import 'package:bcsv_flutter_project/utilities/quick_action_config.dart';
import 'package:bcsv_flutter_project/presentation/providers/quick_action_provider.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/glass_card.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/section_header.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/badge_count.dart';
import 'package:bcsv_flutter_project/presentation/shared/theme/glass_tokens.dart';
import 'package:bcsv_flutter_project/components/appbar_header_text.dart';
import 'package:bcsv_flutter_project/presentation/providers/keyverse_provider.dart';
import 'package:bcsv_flutter_project/presentation/providers/message_provider.dart';
import 'package:bcsv_flutter_project/presentation/providers/opinion_provider.dart';
import 'package:bcsv_flutter_project/presentation/providers/user_name_provider.dart';
import 'package:bcsv_flutter_project/presentation/providers/serving_turn_provider.dart';
import 'package:bcsv_flutter_project/screens/unconfirmed_opinion_screen.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:bcsv_flutter_project/services/background_service.dart';
import 'package:bcsv_flutter_project/utilities/constants.dart';
import 'package:bcsv_flutter_project/utilities/shared_preference.dart';
import 'package:bcsv_flutter_project/domain/entities/message.dart';
import 'dart:async';
import 'dart:developer';

class HomeTab extends ConsumerStatefulWidget {
  const HomeTab({super.key});

  @override
  ConsumerState<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<HomeTab> {
  bool _isStaffOpinionMode = false;
  final _carouselController = PageController();
  Timer? _carouselTimer;
  int _carouselPage = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(keyVerseNotifierProvider.notifier).loadKeyVerse(forceRefresh: false);
      _loadMessagesWithBackgroundRefresh();
      _initializeApp();
      _loadStaffState();
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _carouselController.dispose();
    super.dispose();
  }

  void _startCarouselTimer(int itemCount) {
    _carouselTimer?.cancel();
    if (itemCount <= 1) return;
    _carouselTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      _carouselPage++;
      _carouselController.animateToPage(
        _carouselPage % itemCount,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> _loadStaffState() async {
    final isOpinion = await UserSharedPreferences.isStaffOpinionModeEnabled();
    if (!mounted) return;
    setState(() => _isStaffOpinionMode = isOpinion);
    if (isOpinion) {
      ref.read(unconfirmedOpinionNotifierProvider.notifier).loadIfStaffEnabled();
    }
  }

  Future<void> _initializeApp() async {
    try {
      if (BackgroundService().isInitialized) return;
      BackgroundService().loadSettings(context);
      if (!BackgroundService().hasInternetConnection) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            BackgroundService().showNoInternetAndNavigate(context);
          }
        });
        return;
      }
      BackgroundService().initializeInBackground();
    } catch (e) {
      log('Error during home tab initialization: $e');
    }
  }

  Future<void> _loadMessagesWithBackgroundRefresh() async {
    final notifier = ref.read(messageNotifierProvider.notifier);
    await notifier.loadMessages(forceRefresh: false);
    Future.delayed(const Duration(milliseconds: 500), () async {
      if (mounted) {
        await notifier.loadMessages(forceRefresh: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final keyVerseState = ref.watch(keyVerseNotifierProvider);
    final l10n = AppLocalizations.of(context)!;

    return UpgradeAlert(
      dialogStyle: UpgradeDialogStyle.cupertino,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: AppBarHeaderText(
            text1: l10n.bridgeway,
            text2: l10n.baptistChurch,
          ).animate().fade().scale(duration: 500.ms),
        ),
        body: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildKeyVerseSection(theme, keyVerseState, l10n),
                      const SizedBox(height: 12),
                      _buildPersonalizationCard(theme, l10n),
                      _buildStaffAlertCard(theme, l10n),
                      const SizedBox(height: 20),
                      SectionHeader(title: l10n.sectionQuickActions),
                      _buildQuickActions(theme, l10n),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeyVerseSection(ThemeData theme, dynamic keyVerseState, AppLocalizations l10n) {
    final glass = theme.extension<GlassTokens>();

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.favorite_rounded, size: 16, color: glass?.accentStrong ?? theme.colorScheme.primary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: keyVerseState.keyVerse != null
                    ? Text(
                        keyVerseState.keyVerse!.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.3)
                    : Text(
                        l10n.yearKeyVerse,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
              ),
              if (keyVerseState.keyVerse != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    keyVerseState.keyVerse!.shortReference,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: glass?.accentStrong ?? theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.3),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (keyVerseState.isLoading)
            _buildVerseLoading(theme)
          else if (keyVerseState.keyVerse != null)
            Text(
              keyVerseState.keyVerse!.verse,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                height: 1.5,
                fontFamily: kSystemWideFont,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 700.ms)
          else
            Text(
              l10n.mission_statement_verse,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                height: 1.4,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 700.ms),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).scale(
      begin: const Offset(0.98, 0.98),
      end: const Offset(1.0, 1.0),
    );
  }

  Widget _buildVerseLoading(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Text(
          'Loading...',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalizationCard(ThemeData theme, AppLocalizations l10n) {
    final glass = theme.extension<GlassTokens>();
    final userName = ref.watch(userNameProvider);
    final currentTurn = ref.watch(currentServingTurnProvider);
    final duty = userName != null ? findServingDuty(userName, currentTurn) : null;

    if (duty != null) {
      return GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.volunteer_activism, size: 18, color: glass?.accentStrong ?? theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  l10n.myServingDuty,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const Spacer(),
                Text(
                  duty.date,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '$userName — ${duty.formattedDuties}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ).animate().fadeIn(delay: 400.ms, duration: 400.ms);
    }

    final activeMessages = ref.watch(messagesProvider);
    if (activeMessages.isNotEmpty) {
      return _buildMessageCarousel(theme, l10n, glass, activeMessages);
    }

    return _buildMissionStatementCard(theme, l10n, glass);
  }

  static const _carouselTintColors = [
    Color(0xFF4A90D9), // blue
    Color(0xFF2EAD96), // teal
    Color(0xFFC87E3A), // amber
    Color(0xFF7B61C4), // indigo
    Color(0xFFD45B6A), // rose
    Color(0xFF3DAB5C), // green
  ];

  Widget _buildMessageCarousel(
      ThemeData theme, AppLocalizations l10n, GlassTokens? glass, List<MessageEntity> messages) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startCarouselTimer(messages.length);
    });

    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const MessageListScreen())),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: _carouselTintColors[_carouselPage % _carouselTintColors.length]
              .withValues(alpha: 0.08),
        ),
        child: GlassCard(
          padding: EdgeInsets.zero,
          child: SizedBox(
            height: 100,
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _carouselController,
                    itemCount: messages.length,
                    onPageChanged: (index) {
                      setState(() => _carouselPage = index);
                    },
                    itemBuilder: (_, index) {
                      final msg = messages[index];
                      final tint = _carouselTintColors[index % _carouselTintColors.length];
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.campaign_outlined,
                                    size: 18, color: tint),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    msg.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: tint.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    msg.category,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: tint,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _stripHtml(msg.message),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                                height: 1.4,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                if (messages.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        messages.length,
                        (i) {
                          final dotColor = _carouselTintColors[i % _carouselTintColors.length];
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _carouselPage ? 16 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: i == _carouselPage
                                  ? dotColor
                                  : dotColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 400.ms, duration: 400.ms);
  }

  static String _stripHtml(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .trim();
  }

  Widget _buildMissionStatementCard(ThemeData theme, AppLocalizations l10n, GlassTokens? glass) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.church_outlined, size: 18, color: glass?.accentStrong ?? theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                l10n.missionStatement,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                l10n.missionVerse,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.mission_statement_verse,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
              height: 1.5,
              fontFamily: kSystemWideFont,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms, duration: 400.ms);
  }

  Widget _buildStaffAlertCard(ThemeData theme, AppLocalizations l10n) {
    if (!_isStaffOpinionMode) return const SizedBox.shrink();
    final count = ref.watch(unconfirmedOpinionNotifierProvider);
    if (count <= 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: GestureDetector(
        onTap: () {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => UnconfirmedOpinionsScreen()))
              .then((_) => ref
                  .read(unconfirmedOpinionNotifierProvider.notifier)
                  .loadIfStaffEnabled());
        },
        child: GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.admin_panel_settings,
                  size: 20, color: theme.colorScheme.secondary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.unconfirmed_opinion,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              BadgeCount(count: count),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right,
                  size: 18,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.3)),
            ],
          ),
        ),
      ).animate().fadeIn(delay: 450.ms, duration: 400.ms),
    );
  }

  Widget _buildQuickActionTile(ThemeData theme, AppLocalizations l10n, QuickActionType type, int delayMs) {
    final item = getQuickActionItem(type);
    final unreadCount = ref.watch(unreadMessageCountProvider);
    final int? badge = (type == QuickActionType.message && unreadCount > 0) ? unreadCount : null;

    return _buildGlassTile(
      theme: theme,
      icon: item.icon,
      label: item.label(l10n),
      badge: badge,
      onTap: () => _navigateQuickAction(type),
    ).animate().fadeIn(delay: Duration(milliseconds: delayMs)).slideY(begin: 0.1);
  }

  void _navigateQuickAction(QuickActionType type) {
    final Widget screen = switch (type) {
      QuickActionType.announcement => AnnouncementPage(),
      QuickActionType.servingTurn => const ServingTurnPage(),
      QuickActionType.message => const MessageListScreen(),
      QuickActionType.offering => const OfferingScreen(),
      QuickActionType.dailyBible => const DailyBibleTextScreen(),
      QuickActionType.sermonText => const SundayBibleTextScreen(),
      QuickActionType.bibleSearch => const BibleSearchScreen(),
      QuickActionType.keywordSearch => const BibleKeywordSearchScreen(),
      QuickActionType.opinion => const SubmitOpinionScreen(),
      QuickActionType.keyVerse => const KeyVerseScreen(),
    };
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _buildQuickActions(ThemeData theme, AppLocalizations l10n) {
    final actions = ref.watch(quickActionProvider);
    int delayMs = 600;

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildQuickActionTile(theme, l10n, actions[0], delayMs)),
            const SizedBox(width: 10),
            Expanded(child: _buildQuickActionTile(theme, l10n, actions[1], delayMs + 100)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _buildQuickActionTile(theme, l10n, actions[2], delayMs + 200)),
            const SizedBox(width: 10),
            Expanded(child: _buildQuickActionTile(theme, l10n, actions[3], delayMs + 300)),
          ],
        ),
      ],
    );
  }

  Widget _buildGlassTile({
    required ThemeData theme,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    int? badge,
  }) {
    final glass = theme.extension<GlassTokens>();

    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 72,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: glass?.accentStrong ?? theme.colorScheme.primary, size: 22),
                  if (badge != null && badge > 0) ...[
                    const SizedBox(width: 6),
                    BadgeCount(count: badge),
                  ],
                ],
              ),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
