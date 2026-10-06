import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:bcsv_flutter_project/l10n/app_localizations.dart';
import 'package:bcsv_flutter_project/utilities/shared_preference.dart';

enum QuickActionType {
  announcement,
  servingTurn,
  message,
  offering,
  dailyBible,
  sermonText,
  bibleSearch,
  keywordSearch,
  opinion,
  keyVerse,
}

class QuickActionItem {
  final QuickActionType type;
  final IconData icon;
  final String Function(AppLocalizations l10n) label;

  const QuickActionItem({
    required this.type,
    required this.icon,
    required this.label,
  });
}

const kQuickActionSlotCount = 4;

const kDefaultQuickActions = [
  QuickActionType.announcement,
  QuickActionType.servingTurn,
  QuickActionType.message,
  QuickActionType.offering,
];

final allQuickActions = <QuickActionItem>[
  QuickActionItem(
    type: QuickActionType.announcement,
    icon: Icons.notifications_none,
    label: (l10n) => l10n.announcement,
  ),
  QuickActionItem(
    type: QuickActionType.servingTurn,
    icon: Icons.accessibility_new_outlined,
    label: (l10n) => l10n.servingTurn,
  ),
  QuickActionItem(
    type: QuickActionType.message,
    icon: Icons.mail_outline,
    label: (l10n) => l10n.newMessage,
  ),
  QuickActionItem(
    type: QuickActionType.offering,
    icon: Icons.volunteer_activism,
    label: (l10n) => l10n.offering,
  ),
  QuickActionItem(
    type: QuickActionType.dailyBible,
    icon: Icons.menu_book_outlined,
    label: (l10n) => l10n.dailyBible,
  ),
  QuickActionItem(
    type: QuickActionType.sermonText,
    icon: Icons.library_books_outlined,
    label: (l10n) => l10n.sermonBibleText,
  ),
  QuickActionItem(
    type: QuickActionType.bibleSearch,
    icon: Icons.search,
    label: (l10n) => l10n.bible_search,
  ),
  QuickActionItem(
    type: QuickActionType.keywordSearch,
    icon: Icons.text_fields,
    label: (l10n) => l10n.keywordSearch,
  ),
  QuickActionItem(
    type: QuickActionType.opinion,
    icon: Icons.chat_bubble_outline,
    label: (l10n) => l10n.opinion,
  ),
  QuickActionItem(
    type: QuickActionType.keyVerse,
    icon: Icons.favorite_outline,
    label: (l10n) => l10n.keyVerse,
  ),
];

QuickActionItem getQuickActionItem(QuickActionType type) {
  return allQuickActions.firstWhere((item) => item.type == type);
}

const _storageKey = 'quick_action_selection';

List<QuickActionType> loadSelectedQuickActions() {
  final json = UserSharedPreferences.getString(_storageKey);
  if (json == null) return List.from(kDefaultQuickActions);
  try {
    final list = (jsonDecode(json) as List).cast<String>();
    final types = list
        .map((name) {
          try {
            return QuickActionType.values.byName(name);
          } catch (_) {
            return null;
          }
        })
        .whereType<QuickActionType>()
        .toList();
    if (types.length < kQuickActionSlotCount) {
      return List.from(kDefaultQuickActions);
    }
    return types.take(kQuickActionSlotCount).toList();
  } catch (_) {
    return List.from(kDefaultQuickActions);
  }
}

Future<void> saveSelectedQuickActions(List<QuickActionType> selected) async {
  final json = jsonEncode(selected.map((t) => t.name).toList());
  await UserSharedPreferences.setString(_storageKey, json);
}
