import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';

/// Persisted user preferences and daily goals.
class UserSettings {
  const UserSettings({
    required this.userId,
    this.dailyScreenTimeGoalMinutes =
        AppConstants.defaultDailyScreenTimeGoalMinutes,
    this.dailyStudyGoalMinutes = AppConstants.defaultDailyStudyGoalMinutes,
    this.dailyFocusGoalMinutes = AppConstants.defaultDailyFocusGoalMinutes,
    this.themeMode = ThemeMode.system,
    this.languageCode = 'en',
    this.compactLayout = false,
    this.reduceAnimations = false,
    required this.updatedAt,
  });

  final String userId;
  final int dailyScreenTimeGoalMinutes;
  final int dailyStudyGoalMinutes;
  final int dailyFocusGoalMinutes;
  final ThemeMode themeMode;
  final String languageCode;
  final bool compactLayout;
  final bool reduceAnimations;
  final DateTime updatedAt;

  UserSettings copyWith({
    int? dailyScreenTimeGoalMinutes,
    int? dailyStudyGoalMinutes,
    int? dailyFocusGoalMinutes,
    ThemeMode? themeMode,
    String? languageCode,
    bool? compactLayout,
    bool? reduceAnimations,
    DateTime? updatedAt,
  }) {
    return UserSettings(
      userId: userId,
      dailyScreenTimeGoalMinutes:
          dailyScreenTimeGoalMinutes ?? this.dailyScreenTimeGoalMinutes,
      dailyStudyGoalMinutes:
          dailyStudyGoalMinutes ?? this.dailyStudyGoalMinutes,
      dailyFocusGoalMinutes:
          dailyFocusGoalMinutes ?? this.dailyFocusGoalMinutes,
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      compactLayout: compactLayout ?? this.compactLayout,
      reduceAnimations: reduceAnimations ?? this.reduceAnimations,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'user_id': userId,
      'daily_screen_time_goal_minutes': dailyScreenTimeGoalMinutes,
      'daily_study_goal_minutes': dailyStudyGoalMinutes,
      'daily_focus_goal_minutes': dailyFocusGoalMinutes,
      'theme_mode': themeMode.name,
      'language_code': languageCode,
      'compact_layout': compactLayout ? 1 : 0,
      'reduce_animations': reduceAnimations ? 1 : 0,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory UserSettings.fromMap(Map<String, Object?> map) {
    final modeStr = map['theme_mode'] as String? ?? 'system';
    final mode = ThemeMode.values.firstWhere(
      (e) => e.name == modeStr,
      orElse: () => ThemeMode.system,
    );
    return UserSettings(
      userId: map['user_id']! as String,
      dailyScreenTimeGoalMinutes:
          map['daily_screen_time_goal_minutes'] as int? ??
              AppConstants.defaultDailyScreenTimeGoalMinutes,
      dailyStudyGoalMinutes: map['daily_study_goal_minutes'] as int? ??
          AppConstants.defaultDailyStudyGoalMinutes,
      dailyFocusGoalMinutes: map['daily_focus_goal_minutes'] as int? ??
          AppConstants.defaultDailyFocusGoalMinutes,
      themeMode: mode,
      languageCode: map['language_code'] as String? ?? 'en',
      compactLayout: (map['compact_layout'] as int? ?? 0) == 1,
      reduceAnimations: (map['reduce_animations'] as int? ?? 0) == 1,
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }
}
