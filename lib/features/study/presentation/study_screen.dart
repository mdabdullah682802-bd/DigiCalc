import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/demo_data_badge.dart';
import '../../../core/widgets/progress_stat_bar.dart';
import '../../../core/widgets/section_header.dart';

class StudyScreen extends StatelessWidget {
  const StudyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Study'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.md),
            child: Center(child: DemoDataBadge()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Study Overview', style: theme.textTheme.titleMedium),
                    Chip(
                      avatar: const Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: AppColors.warning,
                      ),
                      label: const Text('5-Day Streak'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _StudyStat(label: 'Today', value: '1h 35m'),
                    _StudyStat(label: 'This Week', value: '9h 30m'),
                    _StudyStat(label: 'This Month', value: '38h 15m'),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                const ProgressStatBar(
                  label: 'Daily Study Goal (2h)',
                  valueLabel: '79%',
                  progress: 0.79,
                  color: AppColors.success,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const SectionHeader(title: 'Academic Workspace'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 1.35,
            children: [
              _StudyModuleTile(
                icon: Icons.calendar_today_rounded,
                color: AppColors.primary,
                title: 'Study Planner',
                subtitle: 'Schedules & goals',
                onTap: () => context.go('/study/planner'),
              ),
              _StudyModuleTile(
                icon: Icons.timer_outlined,
                color: AppColors.success,
                title: 'Study Timer',
                subtitle: 'Normal & Pomodoro',
                onTap: () => context.go('/study/timer'),
              ),
              _StudyModuleTile(
                icon: Icons.library_books_outlined,
                color: AppColors.accentDark,
                title: 'Subjects',
                subtitle: 'Topics & chapters',
                onTap: () => context.go('/study/subjects'),
              ),
              _StudyModuleTile(
                icon: Icons.note_alt_outlined,
                color: AppColors.warning,
                title: 'Notes & Docs',
                subtitle: 'Offline & bookmarked',
                onTap: () => context.go('/study/notes'),
              ),
              _StudyModuleTile(
                icon: Icons.event_available_outlined,
                color: AppColors.error,
                title: 'Exams & Tasks',
                subtitle: 'Countdowns & due dates',
                onTap: () => context.go('/study/exams'),
              ),
              _StudyModuleTile(
                icon: Icons.style_outlined,
                color: AppColors.categoryGaming,
                title: 'Study Tools',
                subtitle: 'Flashcards & review',
                onTap: () => context.go('/study/tools'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StudyStat extends StatelessWidget {
  const _StudyStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: theme.textTheme.titleLarge),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _StudyModuleTile extends StatelessWidget {
  const _StudyModuleTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 28),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              Text(subtitle, style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
