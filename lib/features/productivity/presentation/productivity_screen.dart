import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_header.dart';

class ProductivityScreen extends StatelessWidget {
  const ProductivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Productivity')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            backgroundColor: AppColors.surfaceVariantDark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.center_focus_strong_rounded,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Deep Focus Environment',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '25:00 Pomodoro · Ready',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Eliminate distractions, track interruptions, and earn XP.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'Launch Focus Session',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => context.go('/productivity/focus'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const SectionHeader(title: 'Productivity Tools'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 1.35,
            children: [
              _ToolCard(
                icon: Icons.check_circle_outline_rounded,
                color: AppColors.primary,
                title: 'Task Manager',
                subtitle: 'Priorities & subtasks',
                onTap: () => context.go('/productivity/tasks'),
              ),
              _ToolCard(
                icon: Icons.repeat_rounded,
                color: AppColors.success,
                title: 'Habit Tracker',
                subtitle: 'Streaks & calendars',
                onTap: () => context.go('/productivity/habits'),
              ),
              _ToolCard(
                icon: Icons.block_rounded,
                color: AppColors.error,
                title: 'App Blocking',
                subtitle: 'Limits & schedules',
                onTap: () => context.go('/productivity/blocking'),
              ),
              _ToolCard(
                icon: Icons.emoji_events_outlined,
                color: AppColors.warning,
                title: 'Goals & Rewards',
                subtitle: 'XP, levels & badges',
                onTap: () => context.go('/productivity/goals'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            onTap: () => context.go('/productivity/detox'),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.accentDark.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.phonelink_off_rounded,
                    color: AppColors.accentDark,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Digital Detox Challenges',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        '1h, 3h, 6h, 12h, 24h or custom screen-free challenges',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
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
