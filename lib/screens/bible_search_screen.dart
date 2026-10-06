import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:bcsv_flutter_project/services/bible_database_service.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/glass_card.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/section_header.dart';

class BibleSearchScreen extends StatefulWidget {
  const BibleSearchScreen({super.key});

  @override
  State<BibleSearchScreen> createState() => _BibleSearchScreenState();
}

class _BibleSearchScreenState extends State<BibleSearchScreen> {
  bool _isLoading = false;
  String _selectedTestament = 'new';
  String? _selectedBook;

  final _startChapCtrl = TextEditingController();
  final _startVerseCtrl = TextEditingController();
  final _endChapCtrl = TextEditingController();
  final _endVerseCtrl = TextEditingController();

  List<Map<String, dynamic>> _results = [];

  static const _oldTestamentBooks = [
    '창세기', '출애굽기', '레위기', '민수기', '신명기', '여호수아', '사사기',
    '룻기', '사무엘상', '사무엘하', '열왕기상', '열왕기하', '역대상', '역대하',
    '에스라', '느헤미야', '에스더', '욥기', '시편', '잠언', '전도서', '아가',
    '이사야', '예레미야', '예레미야 애가', '에스겔', '다니엘', '호세아', '요엘',
    '아모스', '오바댜', '요나', '미가', '나훔', '하박국', '스바냐', '학개',
    '스가랴', '말라기',
  ];

  static const _newTestamentBooks = [
    '마태복음', '마가복음', '누가복음', '요한복음', '사도행전', '로마서',
    '고린도전서', '고린도후서', '갈라디아서', '에베소서', '빌립보서', '골로새서',
    '데살로니가전서', '데살로니가후서', '디모데전서', '디모데후서', '디도서',
    '빌레몬서', '히브리서', '야고보서', '베드로전서', '베드로후서', '요한일서',
    '요한이서', '요한삼서', '유다서', '요한계시록',
  ];

  List<String> get _books =>
      _selectedTestament == 'new' ? _newTestamentBooks : _oldTestamentBooks;

  @override
  void dispose() {
    _startChapCtrl.dispose();
    _startVerseCtrl.dispose();
    _endChapCtrl.dispose();
    _endVerseCtrl.dispose();
    super.dispose();
  }

  void _clearInputs() {
    _startChapCtrl.clear();
    _startVerseCtrl.clear();
    _endChapCtrl.clear();
    _endVerseCtrl.clear();
    setState(() => _results = []);
  }

  void _copyVerse(Map<String, dynamic> verse) {
    final text =
        '${verse['book']} ${verse['chapterVerse']} — ${verse['text']}';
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

  String get _searchedReference {
    if (_selectedBook == null) return '';
    final sc = _startChapCtrl.text;
    final sv = _startVerseCtrl.text;
    final ec = _endChapCtrl.text;
    final ev = _endVerseCtrl.text;

    var ref = '$_selectedBook $sc';
    if (sv.isNotEmpty) ref += ':$sv';
    if (ec.isNotEmpty || ev.isNotEmpty) {
      ref += '-';
      if (ec.isNotEmpty && ec != sc) ref += '$ec:';
      if (ev.isNotEmpty) ref += ev;
    }
    return ref;
  }

  Future<void> _fetchVerses() async {
    FocusScope.of(context).unfocus();

    final book = _selectedBook;
    final startChap = _startChapCtrl.text.trim();

    if (book == null || startChap.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('책 이름과 시작 장을 입력해주세요.')),
      );
      return;
    }

    final startVerse = _startVerseCtrl.text.trim();
    final endChap = _endChapCtrl.text.trim();
    final endVerse = _endVerseCtrl.text.trim();

    if (startVerse.isEmpty && (endChap.isNotEmpty || endVerse.isNotEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('시작 절이 없으면 범위 입력이 올바르지 않습니다.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _results = [];
    });

    try {
      final searchResults = await BibleDatabaseService().searchByReference(
        book: book,
        startChap: int.parse(startChap),
        startVerse: startVerse.isNotEmpty ? startVerse : null,
        endChap: endChap.isNotEmpty ? endChap : null,
        endVerse: endVerse.isNotEmpty ? endVerse : null,
      );
      if (mounted) {
        setState(
            () => _results = List<Map<String, dynamic>>.from(searchResults));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('검색 중 오류가 발생했습니다.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
              l10n.bible_search,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            Text(
              l10n.bibleSearchScreenSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
        centerTitle: false,
        toolbarHeight: 64,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _buildTestamentToggle(theme, l10n),
          const SizedBox(height: 12),
          _buildBookDropdown(theme, l10n),
          const SizedBox(height: 16),
          SectionHeader(title: l10n.bibleSearchRangeSection),
          const SizedBox(height: 8),
          _buildRangeInputs(theme, l10n),
          const SizedBox(height: 16),
          _buildSearchButton(theme, l10n),
          if (_results.isNotEmpty) ...[
            const SizedBox(height: 20),
            _buildResultsHeader(theme, l10n),
            const SizedBox(height: 8),
            ..._results.asMap().entries.map((entry) =>
                _buildResultCard(theme, entry.value, entry.key)),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }

  Widget _buildTestamentToggle(ThemeData theme, AppLocalizations l10n) {
    return SegmentedButton<String>(
      segments: [
        ButtonSegment(
          value: 'old',
          label: Text(l10n.bible_old_testament),
        ),
        ButtonSegment(
          value: 'new',
          label: Text(l10n.bible_new_testament),
        ),
      ],
      selected: {_selectedTestament},
      onSelectionChanged: (selected) {
        setState(() {
          _selectedTestament = selected.first;
          _selectedBook = _books.first;
          _clearInputs();
        });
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
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _buildBookDropdown(ThemeData theme, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.12),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.menu_book_outlined,
              size: 20,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedBook,
                hint: Text(
                  l10n.bibleSearchBookHint,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
                  ),
                ),
                isExpanded: true,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
                items: _books
                    .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedBook = val;
                    _clearInputs();
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRangeInputs(ThemeData theme, AppLocalizations l10n) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
                child: _buildNumberField(
                    theme, l10n.bibleSearchStartChapter, _startChapCtrl)),
            const SizedBox(width: 12),
            Expanded(
                child: _buildNumberField(
                    theme, l10n.bibleSearchStartVerse, _startVerseCtrl)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
                child: _buildNumberField(
                    theme, l10n.bibleSearchEndChapter, _endChapCtrl)),
            const SizedBox(width: 12),
            Expanded(
                child: _buildNumberField(
                    theme, l10n.bibleSearchEndVerse, _endVerseCtrl)),
          ],
        ),
      ],
    );
  }

  Widget _buildNumberField(
      ThemeData theme, String label, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(
        labelText: label,
        labelStyle: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.12),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      style: theme.textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurface,
      ),
    );
  }

  Widget _buildSearchButton(ThemeData theme, AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: _isLoading ? null : _fetchVerses,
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
    );
  }

  void _copyAll() {
    if (_results.isEmpty) return;
    final buf = StringBuffer();
    for (final verse in _results) {
      buf.writeln(
          '${verse['book']} ${verse['chapterVerse']} — ${verse['text']}');
    }
    Clipboard.setData(ClipboardData(text: buf.toString().trimRight()));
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

  Widget _buildResultsHeader(ThemeData theme, AppLocalizations l10n) {
    return Row(
      children: [
        SectionHeader(
          title: l10n.bibleSearchResultHeader,
          padding: EdgeInsets.zero,
        ),
        const Spacer(),
        Text(
          _searchedReference,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: _copyAll,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(Icons.copy_all_outlined,
                size: 18,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
          ),
        ),
      ],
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
                InkWell(
                  onTap: () => _copyVerse(verse),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(Icons.copy_outlined,
                        size: 18,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.35)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SelectableText(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index.clamp(0, 10) * 50).ms);
  }
}
