import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:bcsv_flutter_project/presentation/providers/sunday_bible_text_provider.dart';
import 'package:bcsv_flutter_project/domain/entities/sunday_bible_text.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/loading_shimmer.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/empty_state.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/error_state.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/glass_card.dart';
import 'package:bcsv_flutter_project/screens/sunday_bible_text_detail_screen.dart';

class SundayBibleTextScreen extends ConsumerStatefulWidget {
  const SundayBibleTextScreen({super.key});

  @override
  ConsumerState<SundayBibleTextScreen> createState() =>
      _SundayBibleTextScreenState();
}

class _SundayBibleTextScreenState extends ConsumerState<SundayBibleTextScreen> {
  final _searchCtrl = TextEditingController();
  int _selectedYear = DateTime.now().year;
  int? _selectedMonth = DateTime.now().month;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _performSearch();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _performSearch() async {
    final notifier = ref.read(sundayBibleTextNotifierProvider.notifier);
    final currentFilter = ref.read(sundayBibleTextNotifierProvider).filter;

    if (_selectedYear != currentFilter.year) {
      await notifier.setYear(_selectedYear);
    }

    final keyword = _searchCtrl.text.trim();
    if (keyword.isNotEmpty) {
      await notifier.setKeyword(keyword);
    } else if (_selectedMonth != null) {
      await notifier.setMonth(_selectedMonth);
    } else {
      await notifier.clearFilters();
    }
  }

  Future<void> _refreshData() async {
    await ref.read(sundayBibleTextNotifierProvider.notifier).refresh();
  }

  void _onMonthSelected(int? month) {
    setState(() => _selectedMonth = month);
    _searchCtrl.clear();
    final notifier = ref.read(sundayBibleTextNotifierProvider.notifier);
    if (month != null) {
      notifier.setMonth(month);
    } else {
      notifier.clearFilters();
    }
  }

  void _onYearChange(int delta) {
    setState(() {
      _selectedYear += delta;
      _selectedMonth = null;
    });
    _searchCtrl.clear();
    ref.read(sundayBibleTextNotifierProvider.notifier).setYear(_selectedYear);
  }

  void _onSearch() {
    FocusScope.of(context).unfocus();
    final keyword = _searchCtrl.text.trim();
    if (keyword.isNotEmpty) {
      setState(() => _selectedMonth = null);
      ref
          .read(sundayBibleTextNotifierProvider.notifier)
          .setKeyword(keyword);
    }
  }

  List<int> _getAvailableMonths() {
    final now = DateTime.now();
    if (_selectedYear == now.year) {
      return List.generate(now.month, (i) => now.month - i);
    }
    return List.generate(12, (i) => 12 - i);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(sundayBibleTextNotifierProvider);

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
          l10n.sermonTextScreenTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          _buildSearchBar(theme, l10n),
          _buildYearNavigation(theme),
          _buildMonthChips(theme, l10n),
          const SizedBox(height: 4),
          Expanded(
            child: state.isLoading
                ? const LoadingIndicator(
                    style: LoadingStyle.spinner, size: 50.0)
                : state.hasError
                    ? ErrorState(
                        title: l10n.sermonTextScreenTitle,
                        message: state.errorMessage,
                        errorType: ErrorType.unknown,
                        onRetry: _refreshData,
                        retryLabel: l10n.tryAgain,
                      )
                    : state.isEmpty
                        ? EmptyState(
                            icon: Icons.menu_book_outlined,
                            title: l10n.sermonTextScreenTitle,
                            message: l10n.sermonTextFooterNote,
                            actionLabel: l10n.tryAgain,
                            onAction: _refreshData,
                          )
                        : RefreshIndicator(
                            onRefresh: _refreshData,
                            child: _buildResultList(theme, l10n, state.texts),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(ThemeData theme, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _onSearch(),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search,
                    color: theme.colorScheme.onSurface
                        .withValues(alpha: 0.4)),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.4),
                            size: 20),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                          _performSearch();
                        },
                      )
                    : null,
                hintText: l10n.sermonTextSearchHint,
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface
                      .withValues(alpha: 0.35),
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.3),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: theme.colorScheme.onSurface
                        .withValues(alpha: 0.08),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: theme.colorScheme.primary,
                    width: 1.5,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildYearNavigation(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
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
      ),
    );
  }

  Widget _buildMonthChips(ThemeData theme, AppLocalizations l10n) {
    final months = _getAvailableMonths();

    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _buildChip(
              theme: theme,
              label: l10n.sermonTextAllMonths,
              selected: _selectedMonth == null,
              onTap: () => _onMonthSelected(null),
            ),
          ),
          ...months.map((month) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _buildChip(
                  theme: theme,
                  label: l10n.sermonTextMonthSuffix(month),
                  selected: _selectedMonth == month,
                  onTap: () => _onMonthSelected(month),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildChip({
    required ThemeData theme,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: selected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurface.withValues(alpha: 0.7),
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildResultList(ThemeData theme, AppLocalizations l10n,
      List<SundayBibleTextEntity> texts) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: texts.length + 1,
      itemBuilder: (context, index) {
        if (index == texts.length) {
          return _buildFooterNote(theme, l10n);
        }
        return _buildSermonCard(theme, l10n, texts[index], index);
      },
    );
  }

  Widget _buildSermonCard(ThemeData theme, AppLocalizations l10n,
      SundayBibleTextEntity text, int index) {
    final dateDisplay = _formatSermonDate(text.date, l10n);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        borderRadius: BorderRadius.circular(14),
        padding: EdgeInsets.zero,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SundayBibleTextDetailScreen(text: text),
              ),
            );
          },
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.description_outlined,
                      size: 20, color: theme.colorScheme.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dateDisplay,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.45),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        text.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        text.bibleChapter,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right,
                    size: 20,
                    color: theme.colorScheme.onSurface
                        .withValues(alpha: 0.3)),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index.clamp(0, 10) * 50).ms);
  }

  Widget _buildFooterNote(ThemeData theme, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline,
              size: 14,
              color:
                  theme.colorScheme.onSurface.withValues(alpha: 0.4)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              l10n.sermonTextFooterNote,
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
    );
  }

  String _formatSermonDate(String dateStr, AppLocalizations l10n) {
    try {
      final dt = DateTime.parse(dateStr);
      return '${dt.year}-${_pad(dt.month)}-${_pad(dt.day)} ${l10n.sermonTextSunday}';
    } catch (_) {
      return dateStr;
    }
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}
