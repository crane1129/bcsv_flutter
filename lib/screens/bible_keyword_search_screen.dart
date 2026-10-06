import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:bcsv_flutter_project/services/bible_database_service.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/glass_card.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/section_header.dart';

class BibleKeywordSearchScreen extends StatefulWidget {
  const BibleKeywordSearchScreen({super.key});

  @override
  State<BibleKeywordSearchScreen> createState() =>
      _BibleKeywordSearchScreenState();
}

class _BibleKeywordSearchScreenState extends State<BibleKeywordSearchScreen> {
  final _keywordCtrl = TextEditingController();
  bool _isLoading = false;
  List<Map<String, dynamic>> _results = [];
  String _searchedKeyword = '';

  @override
  void dispose() {
    _keywordCtrl.dispose();
    super.dispose();
  }

  Future<void> _searchKeyword() async {
    FocusScope.of(context).unfocus();
    final keyword = _keywordCtrl.text.trim();
    if (keyword.isEmpty) return;

    setState(() {
      _isLoading = true;
      _results = [];
      _searchedKeyword = keyword;
    });

    try {
      final searchResults =
          await BibleDatabaseService().searchByKeyword(keyword);
      if (mounted) {
        setState(() {
          _results = List<Map<String, dynamic>>.from(searchResults);
        });
      }
    } catch (_) {
      // search failed silently — results stay empty
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _copyVerse(Map<String, dynamic> verse) {
    final text = '${verse['book']} ${verse['chapterVerse']} — ${verse['text']}';
    Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.keywordSearchCopied),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.keywordSearch,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            Text(
              l10n.keywordSearchScreenSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
        centerTitle: false,
        toolbarHeight: 64,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              children: [
                TextField(
                  controller: _keywordCtrl,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _searchKeyword(),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.4)),
                    suffixIcon: _keywordCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.close,
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.4),
                                size: 20),
                            onPressed: () {
                              _keywordCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    hintText: l10n.keywordSearchEmptyHint,
                    hintStyle: theme.textTheme.bodyLarge?.copyWith(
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
                        horizontal: 16, vertical: 14),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isLoading ? null : _searchKeyword,
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: theme.colorScheme.onPrimary,
                            ),
                          )
                        : Text(
                            l10n.search,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onPrimary,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
          if (_results.isNotEmpty || (_searchedKeyword.isNotEmpty && !_isLoading))
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Row(
                children: [
                  SectionHeader(
                    title: l10n.keywordSearchResultHeader,
                    padding: EdgeInsets.zero,
                  ),
                  const Spacer(),
                  Text(
                    l10n.keywordSearchResultCount(_results.length),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.5),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: _results.isEmpty && _searchedKeyword.isNotEmpty && !_isLoading
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off_outlined,
                            size: 48,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.25)),
                        const SizedBox(height: 12),
                        Text(
                          l10n.keywordSearchNoResults,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _results.length + (_results.isNotEmpty ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _results.length) {
                        return _buildFooterNote(theme, l10n);
                      }
                      return _buildResultCard(
                              theme, _results[index], index)
                          .animate()
                          .fadeIn(delay: (index.clamp(0, 10) * 50).ms);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(
      ThemeData theme, Map<String, dynamic> verse, int index) {
    final book = verse['book'] as String? ?? '';
    final chapterVerse = verse['chapterVerse'] as String? ?? '';
    final text = verse['text'] as String? ?? '';
    final reference = '$book $chapterVerse';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        borderRadius: BorderRadius.circular(14),
        padding: EdgeInsets.zero,
        child: InkWell(
          onTap: () => _copyVerse(verse),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        reference,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right,
                        size: 20,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.3)),
                  ],
                ),
                const SizedBox(height: 6),
                _buildHighlightedText(theme, text, _searchedKeyword),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightedText(
      ThemeData theme, String text, String keyword) {
    if (keyword.isEmpty) {
      return Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
          height: 1.5,
        ),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      );
    }

    final lowerText = text.toLowerCase();
    final lowerKeyword = keyword.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final idx = lowerText.indexOf(lowerKeyword, start);
      if (idx == -1) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: text.substring(start, idx)));
      }
      spans.add(TextSpan(
        text: text.substring(idx, idx + keyword.length),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ));
      start = idx + keyword.length;
    }

    return RichText(
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
          height: 1.5,
        ),
        children: spans,
      ),
    );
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
              l10n.keywordSearchFooterNote,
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
}
