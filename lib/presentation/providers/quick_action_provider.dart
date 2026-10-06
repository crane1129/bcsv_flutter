import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bcsv_flutter_project/utilities/quick_action_config.dart';

final quickActionProvider =
    NotifierProvider<QuickActionNotifier, List<QuickActionType>>(
        QuickActionNotifier.new);

class QuickActionNotifier extends Notifier<List<QuickActionType>> {
  @override
  List<QuickActionType> build() => loadSelectedQuickActions();

  Future<void> replace(int index, QuickActionType newType) async {
    final updated = List<QuickActionType>.from(state);
    updated[index] = newType;
    await saveSelectedQuickActions(updated);
    state = updated;
  }
}
