import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bcsv_flutter_project/utilities/shared_preference.dart';
import 'package:bcsv_flutter_project/domain/entities/serving_turn.dart';

class UserNameNotifier extends StateNotifier<String?> {
  UserNameNotifier() : super(UserSharedPreferences.getUserName());

  Future<void> setName(String? name) async {
    await UserSharedPreferences.setUserName(name);
    state = name;
  }

  Future<void> clearName() async {
    await UserSharedPreferences.setUserName(null);
    state = null;
  }
}

final userNameProvider =
    StateNotifierProvider<UserNameNotifier, String?>((ref) {
  return UserNameNotifier();
});

final needsOnboardingProvider = Provider<bool>((ref) {
  return ref.watch(userNameProvider) == null;
});

/// Extract unique person names from serving turn data.
///
/// Handles formats:
///   - Simple: "한규호"
///   - English+Korean: "제이미 류"
///   - Group+person: "장년부 보아스A (안윤희)" → extracts "안윤희"
///   - Multiple: "한규호, 홍수현" → splits on comma
List<String> extractNamesFromServingTurns(List<ServingTurnEntity> turns) {
  final names = <String>{};
  for (final turn in turns) {
    _extractFromField(turn.prayer, names);
    _extractFromField(turn.joycorner, names);
    _extractFromField(turn.food, names);
    _extractFromField(turn.babysitter, names);
  }
  final sorted = names.toList()..sort();
  return sorted;
}

void _extractFromField(String field, Set<String> names) {
  if (field.isEmpty) return;
  for (final part in field.split(',')) {
    final trimmed = part.trim();
    if (trimmed.isEmpty) continue;
    final parenMatch = RegExp(r'\(([^)]+)\)').firstMatch(trimmed);
    if (parenMatch != null) {
      final inner = parenMatch.group(1)!.trim();
      // Skip single-letter disambiguators like (A), (B)
      if (inner.length > 1) {
        names.add(inner);
      }
      // Also add the full string for disambiguated names like 김학수(A)
      final beforeParen = trimmed.substring(0, parenMatch.start).trim();
      if (beforeParen.isNotEmpty && parenMatch.group(1)!.trim().length <= 1) {
        names.add(trimmed);
      }
    } else {
      names.add(trimmed);
    }
  }
}

/// Check if user has a serving duty this turn
ServingDutyInfo? findServingDuty(
    String userName, ServingTurnEntity? currentTurn) {
  if (currentTurn == null) return null;

  final duties = <String>[];
  if (_nameMatchesField(userName, currentTurn.prayer)) duties.add('기도');
  if (_nameMatchesField(userName, currentTurn.joycorner)) duties.add('조이코너');
  if (_nameMatchesField(userName, currentTurn.food)) duties.add('음식');
  if (_nameMatchesField(userName, currentTurn.babysitter)) duties.add('베이비시터');

  if (duties.isEmpty) return null;
  return ServingDutyInfo(
    date: currentTurn.date,
    duties: duties,
  );
}

bool _nameMatchesField(String userName, String field) {
  if (field.isEmpty) return false;
  for (final part in field.split(',')) {
    final trimmed = part.trim();
    if (trimmed == userName) return true;
    // Match inside parentheses: "장년부 보아스A (안윤희)" matches "안윤희"
    final parenMatch = RegExp(r'\(([^)]+)\)').firstMatch(trimmed);
    if (parenMatch != null && parenMatch.group(1)!.trim() == userName) {
      return true;
    }
  }
  return false;
}

class ServingDutyInfo {
  final String date;
  final List<String> duties;

  const ServingDutyInfo({required this.date, required this.duties});

  String get formattedDuties => duties.join(', ');
}
