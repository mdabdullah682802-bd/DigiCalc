import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/local/database_helper.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/productivity_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/study_repository.dart';

/// Must be overridden in `ProviderScope` at app startup.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden.');
});

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  final helper = DatabaseHelper();
  ref.onDispose(helper.close);
  return helper;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    dbHelper: ref.watch(databaseHelperProvider),
    prefs: ref.watch(sharedPreferencesProvider),
  );
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(
    dbHelper: ref.watch(databaseHelperProvider),
    prefs: ref.watch(sharedPreferencesProvider),
  );
});

final productivityRepositoryProvider = Provider<ProductivityRepository>((ref) {
  return ProductivityRepository(ref.watch(databaseHelperProvider));
});

final studyRepositoryProvider = Provider<StudyRepository>((ref) {
  return StudyRepository(ref.watch(databaseHelperProvider));
});

final onboardingCompletedProvider = StateProvider<bool>((ref) {
  return ref.watch(settingsRepositoryProvider).isOnboardingCompleted();
});

final themeModeProvider = StateProvider<ThemeMode>((ref) {
  return ref.watch(settingsRepositoryProvider).getThemeMode();
});
