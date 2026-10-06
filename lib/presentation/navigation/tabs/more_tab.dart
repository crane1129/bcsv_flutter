import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bcsv_flutter_project/screens/serving_turn_screen.dart';
import 'package:bcsv_flutter_project/screens/offering_screen.dart';
import 'package:bcsv_flutter_project/screens/submit_opinion_screen.dart';
import 'package:bcsv_flutter_project/screens/reimbursement_screen.dart';
import 'package:bcsv_flutter_project/screens/about_screen.dart';
import 'package:bcsv_flutter_project/screens/setting_screen.dart';
import 'package:bcsv_flutter_project/screens/unconfirmed_opinion_screen.dart';
import 'package:bcsv_flutter_project/screens/message_upload_screen.dart';
import 'package:bcsv_flutter_project/screens/message_management_screen.dart';
import 'package:bcsv_flutter_project/services/api_endpoint.dart';
import 'package:bcsv_flutter_project/utilities/shared_preference.dart';
import 'package:bcsv_flutter_project/presentation/providers/opinion_provider.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/menu_list_tile.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/section_header.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';

class MoreTab extends ConsumerStatefulWidget {
  const MoreTab({super.key});

  @override
  ConsumerState<MoreTab> createState() => _MoreTabState();
}

class _MoreTabState extends ConsumerState<MoreTab> {
  bool _isStaffMessageMode = false;
  bool _isStaffOpinionMode = false;

  @override
  void initState() {
    super.initState();
    _loadStaffMode();
  }

  Future<void> _loadStaffMode() async {
    final isMessage = await UserSharedPreferences.isStaffMessageModeEnabled();
    final isOpinion = await UserSharedPreferences.isStaffOpinionModeEnabled();
    if (!mounted) return;
    setState(() {
      _isStaffMessageMode = isMessage;
      _isStaffOpinionMode = isOpinion;
    });
    if (isOpinion) {
      ref.read(unconfirmedOpinionNotifierProvider.notifier).loadIfStaffEnabled();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final hasUnconfirmed = ref.watch(hasUnconfirmedOpinionsProvider);
    final unconfirmedCount = ref.watch(unconfirmedOpinionNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tabMore,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            Text(
              l10n.moreTabSubtitle,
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
          // --- 나의 활동 ---
          SectionHeader(title: l10n.sectionMyActivity),
          MenuListTile(
            icon: Icons.groups_outlined,
            title: l10n.servingTurn,
            useIconContainer: true,
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => ServingTurnPage())),
          ),
          MenuListTile(
            icon: Icons.favorite_outline,
            title: l10n.offering,
            useIconContainer: true,
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => OfferingScreen())),
          ),
          MenuListTile(
            icon: Icons.receipt_long_outlined,
            title: l10n.reimbursement,
            tag: l10n.tagExternalBrowser,
            useIconContainer: true,
            enabled: ApiEndpoint.apiMap['REIMBURSEMENT'] != null,
            onTap: () {
              final url = ApiEndpoint.apiMap['REIMBURSEMENT'];
              if (url != null) {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => ReimbursementScreen(url: url)));
              }
            },
          ),
          MenuListTile(
            icon: Icons.chat_bubble_outline,
            title: l10n.opinion,
            useIconContainer: true,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => SubmitOpinionScreen())),
          ),
          const SizedBox(height: 8),

          // --- 설정 ---
          SectionHeader(title: l10n.sectionSettings),
          MenuListTile(
            icon: Icons.settings_outlined,
            title: l10n.settings,
            useIconContainer: true,
            onTap: () {
              Navigator.push(context,
                      MaterialPageRoute(builder: (_) => SettingsPage()))
                  .then((_) => _loadStaffMode());
            },
          ),
          MenuListTile(
            icon: Icons.info_outline,
            title: l10n.about,
            useIconContainer: true,
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => AboutScreen())),
          ),

          // --- 스텝 전용 ---
          if (_isStaffOpinionMode || _isStaffMessageMode) ...[
            const SizedBox(height: 8),
            SectionHeader(title: l10n.staff_only_mode),
          ],
          if (_isStaffOpinionMode)
            MenuListTile(
              icon: Icons.admin_panel_settings,
              title: l10n.unconfirmed_opinion,
              iconColor: theme.colorScheme.secondary,
              badge: hasUnconfirmed ? unconfirmedCount : null,
              useIconContainer: true,
              onTap: () {
                Navigator.push(context,
                        MaterialPageRoute(builder: (_) => UnconfirmedOpinionsScreen()))
                    .then((_) => ref
                        .read(unconfirmedOpinionNotifierProvider.notifier)
                        .loadIfStaffEnabled());
              },
            ),
          if (_isStaffMessageMode) ...[
            MenuListTile(
              icon: Icons.cloud_upload_rounded,
              title: l10n.uploadMessage,
              iconColor: theme.colorScheme.secondary,
              useIconContainer: true,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => MessageUploadScreen())),
            ),
            MenuListTile(
              icon: Icons.edit_note_rounded,
              title: l10n.manageMessages,
              iconColor: theme.colorScheme.secondary,
              useIconContainer: true,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => MessageManagementScreen())),
            ),
          ],
        ],
      ),
    );
  }
}
