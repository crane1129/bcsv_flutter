import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bcsv_flutter_project/screens/announcement_screen.dart';
import 'package:bcsv_flutter_project/screens/message_list.dart';
import 'package:bcsv_flutter_project/components/webview/webview_screen.dart';
import 'package:bcsv_flutter_project/services/api_endpoint.dart';
import 'package:bcsv_flutter_project/presentation/providers/message_provider.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/menu_list_tile.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';

class NewsTab extends ConsumerWidget {
  const NewsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final unreadCount = ref.watch(unreadMessageCountProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tabNews,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            Text(
              l10n.newsTabSubtitle,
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
            icon: Icons.article_outlined,
            title: l10n.newMessage,
            subtitle: l10n.newMessageSubtitle,
            badge: unreadCount > 0 ? unreadCount : null,
            useIconContainer: true,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => MessageListScreen())),
          ),
          MenuListTile(
            icon: Icons.campaign_outlined,
            title: l10n.announcement,
            subtitle: l10n.announcementSubtitle,
            useIconContainer: true,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => AnnouncementPage())),
          ),
          MenuListTile(
            icon: Icons.play_circle_outline,
            title: l10n.youtubeLive,
            subtitle: l10n.youtubeLiveSubtitle,
            tag: l10n.tagInAppWebview,
            useIconContainer: true,
            enabled: ApiEndpoint.apiMap['YOUTUBE_LIVE'] != null,
            onTap: () {
              final url = ApiEndpoint.apiMap['YOUTUBE_LIVE'];
              if (url != null) {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WebViewApp(
                          url: url, title1: l10n.youtubeLive, title2: ''),
                    ));
              }
            },
          ),
          MenuListTile(
            icon: Icons.video_library_outlined,
            title: l10n.sermonArchives,
            subtitle: l10n.sermonArchivesSubtitle,
            tag: l10n.tagInAppWebview,
            useIconContainer: true,
            enabled: ApiEndpoint.apiMap['SERMON_YOUTUBE'] != null,
            onTap: () {
              final url = ApiEndpoint.apiMap['SERMON_YOUTUBE'];
              if (url != null) {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WebViewApp(
                          url: url,
                          title1: l10n.sermonArchives,
                          title2: ''),
                    ));
              }
            },
          ),
        ],
      ),
    );
  }
}
