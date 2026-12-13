import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Clearly labeled sample/demo data used when Android Usage Access is not yet
/// granted or before the user records live sessions.
class WellbeingDemoData {
  WellbeingDemoData._();

  static const int todayScreenMinutes = 148; // 2h 28m
  static const int dailyGoalMinutes = 180; // 3h
  static const int todayStudyMinutes = 95; // 1h 35m
  static const int todayFocusMinutes = 75; // 1h 15m
  static const int productivityScore = 84;
  static const int goalCompletionPercent = 78;

  static const List<DemoAppUsage> topApps = [
    DemoAppUsage(
      name: 'YouTube',
      category: 'Entertainment',
      minutes: 46,
      opens: 14,
      color: AppColors.categoryEntertainment,
      icon: Icons.play_circle_outline_rounded,
    ),
    DemoAppUsage(
      name: 'Instagram',
      category: 'Social Media',
      minutes: 34,
      opens: 21,
      color: AppColors.categorySocial,
      icon: Icons.photo_camera_outlined,
    ),
    DemoAppUsage(
      name: 'Notion',
      category: 'Productivity',
      minutes: 28,
      opens: 9,
      color: AppColors.categoryProductivity,
      icon: Icons.edit_note_rounded,
    ),
    DemoAppUsage(
      name: 'Coursera',
      category: 'Education',
      minutes: 24,
      opens: 5,
      color: AppColors.categoryEducation,
      icon: Icons.school_outlined,
    ),
    DemoAppUsage(
      name: 'Chess',
      category: 'Gaming',
      minutes: 16,
      opens: 4,
      color: AppColors.categoryGaming,
      icon: Icons.extension_outlined,
    ),
  ];

  static const List<double> weeklyScreenHours = [
    2.4,
    3.1,
    2.8,
    3.6,
    2.2,
    4.0,
    2.5,
  ];

  static const List<double> monthlyTrendHours = [
    3.4,
    3.1,
    2.9,
    2.7,
    2.5,
    2.6,
    2.4,
  ];

  static const List<double> heatmap28Days = [
    0.2, 0.5, 0.7, 0.4, 0.8, 0.9, 0.3,
    0.4, 0.6, 0.5, 0.9, 0.7, 0.6, 0.2,
    0.3, 0.8, 0.9, 0.6, 0.5, 0.4, 0.7,
    0.5, 0.7, 0.6, 0.8, 0.9, 0.5, 0.4,
  ];

  static const List<DemoTimelineEntry> timeline = [
    DemoTimelineEntry(
      time: '08:30 AM',
      title: 'Deep Focus Session',
      detail: '45m Pomodoro · Zero distractions',
      color: AppColors.primary,
    ),
    DemoTimelineEntry(
      time: '11:15 AM',
      title: 'Data Structures Study',
      detail: '50m · Chapter 4 Binary Trees',
      color: AppColors.success,
    ),
    DemoTimelineEntry(
      time: '02:40 PM',
      title: 'Social Media Break',
      detail: '22m · Within daily limit',
      color: AppColors.categorySocial,
    ),
    DemoTimelineEntry(
      time: '05:00 PM',
      title: 'Evening Review',
      detail: '30m · Completed 4/5 tasks',
      color: AppColors.accentDark,
    ),
  ];

  static const List<String> smartInsights = [
    'Your most productive window this week is between 8:00 AM and 10:30 AM.',
    'Social media usage is 18 minutes lower than yesterday.',
    'Your daily study goal is 79% complete — 25m left to hit your target.',
  ];
}

class DemoAppUsage {
  const DemoAppUsage({
    required this.name,
    required this.category,
    required this.minutes,
    required this.opens,
    required this.color,
    required this.icon,
  });

  final String name;
  final String category;
  final int minutes;
  final int opens;
  final Color color;
  final IconData icon;
}

class DemoTimelineEntry {
  const DemoTimelineEntry({
    required this.time,
    required this.title,
    required this.detail,
    required this.color,
  });

  final String time;
  final String title;
  final String detail;
  final Color color;
}
