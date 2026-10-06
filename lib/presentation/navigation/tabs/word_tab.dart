import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bcsv_flutter_project/screens/sunday_bible_text_screen.dart';
import 'package:bcsv_flutter_project/screens/daily_bible_text_screen.dart';
import 'package:bcsv_flutter_project/screens/bible_search_screen.dart';
import 'package:bcsv_flutter_project/screens/bible_keyword_search_screen.dart';
import 'package:bcsv_flutter_project/screens/keyverse_screen.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/menu_list_tile.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/section_header.dart';
import 'package:bcsv_flutter_project/presentation/providers/daily_bible_provider.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';

class WordTab extends ConsumerWidget {
  const WordTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final dailyState = ref.watch(dailyBibleNotifierProvider);

    final dailySubtitle = dailyState.dailyBible != null
        ? '${l10n.dailyBibleSubtitle} · 오늘: ${dailyState.dailyBible!.title}'
        : l10n.dailyBibleSubtitle;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tabWord,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            Text(
              l10n.wordTabSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
        toolbarHeight: 72,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          MenuListTile(
            icon: Icons.favorite,
            title: l10n.key_verse,
            subtitle: '${DateTime.now().year} ${l10n.keyVerseSubtitle}',
            useIconContainer: true,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => KeyVerseScreen())),
          ),
          MenuListTile(
            icon: Icons.calendar_today_outlined,
            title: l10n.dailyBible,
            subtitle: dailySubtitle,
            useIconContainer: true,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DailyBibleTextScreen())),
          ),
          MenuListTile(
            icon: Icons.chrome_reader_mode_outlined,
            title: l10n.sermonBibleText,
            subtitle: l10n.sermonBibleTextSubtitle,
            useIconContainer: true,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SundayBibleTextScreen())),
          ),
          const SizedBox(height: 8),
          SectionHeader(title: l10n.sectionSearch),
          MenuListTile(
            icon: Icons.screen_search_desktop_outlined,
            title: l10n.bible_search,
            subtitle: l10n.bibleSearchSubtitle,
            useIconContainer: true,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BibleSearchScreen())),
          ),
          MenuListTile(
            icon: Icons.search,
            title: l10n.keywordSearch,
            subtitle: l10n.keywordSearchSubtitle,
            useIconContainer: true,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BibleKeywordSearchScreen())),
          ),
        ],
      ),
    );
  }
}
