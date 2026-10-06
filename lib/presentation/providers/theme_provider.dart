import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bcsv_flutter_project/presentation/shared/theme/app_theme.dart';
import 'package:bcsv_flutter_project/domain/repositories/settings_repository.dart';
import 'package:bcsv_flutter_project/data/repositories/settings_repository_impl.dart';

class ThemeState {
  final ThemeData themeData;
  final int themeIndex;

  const ThemeState({
    required this.themeData,
    required this.themeIndex,
  });

  ThemeState copyWith({
    ThemeData? themeData,
    int? themeIndex,
  }) {
    return ThemeState(
      themeData: themeData ?? this.themeData,
      themeIndex: themeIndex ?? this.themeIndex,
    );
  }
}

class ThemeNotifier extends StateNotifier<ThemeState> {
  final SettingsRepository _repository;

  ThemeNotifier(this._repository)
      : super(ThemeState(
          themeData: AppTheme.light,
          themeIndex: 0,
        ));

  Future<void> initialize() async {
    int index = await _repository.getThemeIndex();
    // Midnight Blue(3) → Dark(1) migration
    if (index == 3) {
      index = 1;
      await _repository.setThemeIndex(index);
    }
    state = ThemeState(
      themeData: AppTheme.getThemeByIndex(index),
      themeIndex: index,
    );
  }

  Future<void> setThemeByIndex(int index) async {
    await _repository.setThemeIndex(index);
    state = ThemeState(
      themeData: AppTheme.getThemeByIndex(index),
      themeIndex: index,
    );
  }

  static ThemeData getThemeByIndex(int index) => AppTheme.getThemeByIndex(index);
}

/// Provider for settings repository
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl();
});

/// Provider for theme state
final themeNotifierProvider =
    StateNotifierProvider<ThemeNotifier, ThemeState>((ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return ThemeNotifier(repository);
});

/// Convenience provider for just the ThemeData
final themeDataProvider = Provider<ThemeData>((ref) {
  return ref.watch(themeNotifierProvider).themeData;
});

/// Convenience provider for just the theme index
final themeIndexProvider = Provider<int>((ref) {
  return ref.watch(themeNotifierProvider).themeIndex;
});
