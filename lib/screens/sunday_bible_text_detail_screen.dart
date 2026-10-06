import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:bcsv_flutter_project/domain/entities/sunday_bible_text.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/section_header.dart';

class SundayBibleTextDetailScreen extends StatelessWidget {
  final SundayBibleTextEntity text;

  const SundayBibleTextDetailScreen({super.key, required this.text});

  String _buildFullText(AppLocalizations l10n) {
    final buf = StringBuffer();
    buf.write(text.bibleText);

    for (final ref in text.references) {
      buf.write('\n\n${l10n.sermonTextRefSection}: ${ref.bibleChapter}\n${ref.bibleText}');
    }

    if (text.reviewQuestion != null) {
      final rq = text.reviewQuestion!;
      buf.write('\n\n${l10n.sermonTextReviewSection}: ');
      if (rq.bibleChapter.isNotEmpty) buf.write('${rq.bibleChapter}\n');
      buf.write(rq.bibleText);
    }

    return buf.toString();
  }

  void _copy(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Clipboard.setData(ClipboardData(text: _buildFullText(l10n)));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.sermonTextCopied),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openPdf(BuildContext context) async {
    final uri = Uri.parse(text.fileUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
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
        title: Text(
          l10n.sermonTextScreenTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          Text(
            text.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            text.bibleChapter,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatDate(text.date, l10n),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _copy(context),
                  icon: Icon(Icons.copy_outlined, size: 18,
                      color: theme.colorScheme.primary),
                  label: Text(l10n.copy),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.primary,
                    side: BorderSide(
                      color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (text.hasPdfAttachment) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openPdf(context),
                    icon: Icon(Icons.picture_as_pdf_outlined, size: 18,
                        color: theme.colorScheme.primary),
                    label: const Text('PDF'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.primary,
                      side: BorderSide(
                        color: theme.colorScheme.primary.withValues(alpha: 0.3),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          Divider(color: theme.colorScheme.onSurface.withValues(alpha: 0.08)),
          const SizedBox(height: 12),
          SectionHeader(title: l10n.sermonTextMainSection),
          const SizedBox(height: 8),
          SelectableText(
            text.bibleText,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.7,
              color: theme.colorScheme.onSurface,
            ),
          ),
          if (text.hasReferences)
            ...text.references.map((ref) => _buildRefSection(
                theme, l10n, ref.bibleChapter, ref.bibleText)),
          if (text.hasReviewQuestion)
            _buildReviewSection(theme, l10n, text.reviewQuestion!),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildRefSection(ThemeData theme, AppLocalizations l10n,
      String chapter, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Divider(color: theme.colorScheme.onSurface.withValues(alpha: 0.08)),
        const SizedBox(height: 12),
        SectionHeader(title: l10n.sermonTextRefSection),
        const SizedBox(height: 4),
        Text(
          chapter,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        SelectableText(
          content,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.7,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewSection(ThemeData theme, AppLocalizations l10n,
      ReviewQuestionEntity rq) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Divider(color: theme.colorScheme.onSurface.withValues(alpha: 0.08)),
        const SizedBox(height: 12),
        SectionHeader(title: l10n.sermonTextReviewSection),
        if (rq.bibleChapter.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            rq.bibleChapter,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
        const SizedBox(height: 8),
        SelectableText(
          rq.bibleText,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.7,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }

  String _formatDate(String dateStr, AppLocalizations l10n) {
    try {
      final dt = DateTime.parse(dateStr);
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${l10n.sermonTextSunday}';
    } catch (_) {
      return dateStr;
    }
  }
}
