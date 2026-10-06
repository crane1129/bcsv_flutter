import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/glass_card.dart';

class MessageUploadScreen extends StatefulWidget {
  const MessageUploadScreen({super.key});

  @override
  State<MessageUploadScreen> createState() => _MessageUploadScreenState();
}

class _MessageUploadScreenState extends State<MessageUploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  final _externalLinkCtrl = TextEditingController();
  final _imagePicker = ImagePicker();

  String _selectedCategory = 'Announcement';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSubmitting = false;
  PlatformFile? _pickedFile;

  final List<String> _categories = [
    'Announcement',
    'News',
    'Event',
    'Prayer',
    'Urgent',
    'Others',
  ];

  @override
  void initState() {
    super.initState();
    _startDate = DateTime.now();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _messageCtrl.dispose();
    _externalLinkCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(_startDate!)) {
          _endDate = null;
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  Future<void> _pickImage() async {
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text('Select Image Source',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          content: Text('Choose how you want to select your image:',
              style: theme.textTheme.bodyMedium),
          actions: [
            TextButton.icon(
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Gallery'),
              onPressed: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
            TextButton.icon(
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Camera'),
              onPressed: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
          ],
        );
      },
    );

    if (source == null) return;

    final xFile = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1920,
      maxHeight: 1920,
    );

    if (xFile != null) {
      final bytes = await xFile.readAsBytes();
      setState(() {
        _pickedFile = PlatformFile(
          name: xFile.name,
          size: bytes.length,
          bytes: bytes,
          path: xFile.path,
        );
      });
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context)!;

    if (!_formKey.currentState!.validate()) return;

    if (_startDate == null) {
      _showSnackBar(l10n.startDateLabel, isError: true);
      return;
    }

    setState(() => _isSubmitting = true);

    final dateFormat = DateFormat('yyyy-MM-dd');
    final messageHtml = _messageCtrl.text.trim().replaceAll('\n', '<br>');

    final data = {
      'title': _titleCtrl.text.trim(),
      'message': messageHtml,
      'category': _selectedCategory,
      'startDate': dateFormat.format(_startDate!),
      'endDate': _endDate != null ? dateFormat.format(_endDate!) : null,
      'externalLink': _externalLinkCtrl.text.trim().isEmpty
          ? null
          : _externalLinkCtrl.text.trim(),
      'fileName': _pickedFile?.name ?? '',
      'fileData':
          _pickedFile != null ? base64Encode(_pickedFile!.bytes!) : null,
    };

    try {
      final uri = Uri.parse(
          'https://bcsv-api.crane1129.workers.dev/api/messageSubmit');
      final res = await http
          .post(uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(data))
          .timeout(const Duration(seconds: 30));

      if (res.statusCode == 200) {
        _titleCtrl.clear();
        _messageCtrl.clear();
        _externalLinkCtrl.clear();
        setState(() {
          _pickedFile = null;
          _startDate = DateTime.now();
          _endDate = null;
          _selectedCategory = 'Announcement';
        });
        if (mounted) _showSnackBar(l10n.uploadSuccess);
      } else {
        if (mounted) _showSnackBar(l10n.opinionSubmitError, isError: true);
      }
    } catch (_) {
      if (mounted) _showSnackBar(l10n.opinionSubmitError, isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  InputDecoration _fieldDecoration(ThemeData theme, String hint,
      {IconData? prefixIcon, bool alignLabelWithHint = false}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
      ),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              size: 20)
          : null,
      alignLabelWithHint: alignLabelWithHint,
      filled: true,
      fillColor:
          theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.error, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new,
                color: theme.colorScheme.onSurface, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            l10n.uploadMessage,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          centerTitle: false,
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              _buildInfoBanner(theme, l10n),
              const SizedBox(height: 20),
              _buildTitleField(theme, l10n),
              const SizedBox(height: 14),
              _buildCategoryField(theme, l10n),
              const SizedBox(height: 14),
              _buildContentField(theme, l10n),
              const SizedBox(height: 14),
              _buildDateSection(theme, l10n),
              const SizedBox(height: 14),
              _buildExternalLinkField(theme, l10n),
              const SizedBox(height: 14),
              _buildImageSection(theme, l10n),
              const SizedBox(height: 24),
              _buildSubmitButton(theme, l10n),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBanner(ThemeData theme, AppLocalizations l10n) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(Icons.cloud_upload_outlined,
              size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.uploadMessageTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.uploadMessageSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleField(ThemeData theme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(theme, '${l10n.messageTitle} *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _titleCtrl,
          style: theme.textTheme.bodyMedium,
          decoration: _fieldDecoration(theme, l10n.messageTitle),
          validator: (val) => val == null || val.trim().isEmpty
              ? l10n.pleaseEnterYourOpinion
              : null,
        ),
      ],
    );
  }

  Widget _buildCategoryField(ThemeData theme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(theme, l10n.selectCategory),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _categories.map((cat) {
            final isSelected = _selectedCategory == cat;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = cat),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.colorScheme.onSurface
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurface.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  cat,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isSelected
                        ? theme.colorScheme.surface
                        : theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildContentField(ThemeData theme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(theme, '${l10n.messageContent} *'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _messageCtrl,
          maxLines: 6,
          maxLength: 2000,
          style: theme.textTheme.bodyMedium,
          decoration: _fieldDecoration(theme, l10n.messageContent,
              alignLabelWithHint: true),
          validator: (val) => val == null || val.trim().isEmpty
              ? l10n.pleaseEnterYourOpinion
              : null,
        ),
      ],
    );
  }

  Widget _buildDateSection(ThemeData theme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(theme, l10n.startDateLabel),
        const SizedBox(height: 6),
        _buildDateTile(
          theme: theme,
          date: _startDate,
          placeholder: l10n.startDateLabel,
          onTap: _pickStartDate,
        ),
        const SizedBox(height: 14),
        _buildLabel(theme, '${l10n.endDateLabel} (optional)'),
        const SizedBox(height: 6),
        _buildDateTile(
          theme: theme,
          date: _endDate,
          placeholder: 'No end date',
          onTap: _pickEndDate,
          onClear: _endDate != null ? () => setState(() => _endDate = null) : null,
        ),
      ],
    );
  }

  Widget _buildDateTile({
    required ThemeData theme,
    required DateTime? date,
    required String placeholder,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    final dateFormat = DateFormat('yyyy-MM-dd');

    return GlassCard(
      borderRadius: BorderRadius.circular(12),
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.calendar_today_outlined,
                  size: 20,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  date != null ? dateFormat.format(date) : placeholder,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: date != null
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurface.withValues(alpha: 0.35),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (onClear != null)
                GestureDetector(
                  onTap: onClear,
                  child: Icon(Icons.close,
                      size: 18,
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.4)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExternalLinkField(ThemeData theme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(theme, '${l10n.externalLinkLabel} (optional)'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _externalLinkCtrl,
          style: theme.textTheme.bodyMedium,
          keyboardType: TextInputType.url,
          decoration:
              _fieldDecoration(theme, 'https://', prefixIcon: Icons.link),
        ),
      ],
    );
  }

  Widget _buildImageSection(ThemeData theme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(theme, l10n.attachImageOptional),
        const SizedBox(height: 6),
        GlassCard(
          borderRadius: BorderRadius.circular(12),
          padding: EdgeInsets.zero,
          child: InkWell(
            onTap: _pickImage,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    _pickedFile != null
                        ? Icons.check_circle_outline
                        : Icons.image_outlined,
                    size: 20,
                    color: _pickedFile != null
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _pickedFile != null
                        ? Text(
                            _pickedFile!.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : Text(
                            l10n.opinionPhotoSelect,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                  ),
                  if (_pickedFile != null)
                    GestureDetector(
                      onTap: () {
                        setState(() => _pickedFile = null);
                        _showSnackBar(l10n.opinionImageRemoved);
                      },
                      child: Icon(Icons.close,
                          size: 18,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.4)),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.opinionHeicNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(ThemeData theme, AppLocalizations l10n) {
    return FilledButton(
      onPressed: _isSubmitting ? null : _submit,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: _isSubmitting
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: theme.colorScheme.onPrimary,
              ),
            )
          : Text(l10n.uploadMessage,
              style: const TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 16)),
    );
  }

  Widget _buildLabel(ThemeData theme, String text) {
    return Text(
      text,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurface,
      ),
    );
  }
}
