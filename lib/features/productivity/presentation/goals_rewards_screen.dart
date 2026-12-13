import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/demo_data_badge.dart';
import '../../../core/widgets/progress_stat_bar.dart';

class GoalsRewardsScreen extends StatelessWidget {
  const GoalsRewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Goals & Rewards'),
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
            backgroundColor: AppColors.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Level 7 · Focus Architect',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '1,420 / 1,800 XP to Level 8',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: const LinearProgressIndicator(
                    value: 1420 / 1800,
                    minHeight: 10,
                    backgroundColor: Colors.white24,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                ProgressStatBar(
                  label: 'Daily Focus Goal',
                  valueLabel: '75 / 90m',
                  progress: 75 / 90,
                  color: AppColors.primary,
                ),
                SizedBox(height: AppSpacing.sm),
                ProgressStatBar(
                  label: 'Weekly Study Target',
                  valueLabel: '9.5 / 14h',
                  progress: 9.5 / 14,
                  color: AppColors.success,
                ),
                SizedBox(height: AppSpacing.sm),
                ProgressStatBar(
                  label: 'Monthly Screen Cap Compliance',
                  valueLabel: '22 / 30 days',
                  progress: 22 / 30,
                  color: AppColors.warning,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Achievement Badges', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: const [
              _BadgeChip(
                icon: Icons.bolt_rounded,
                label: 'First Deep Work',
                unlocked: true,
              ),
              _BadgeChip(
                icon: Icons.local_fire_department_rounded,
                label: '7-Day Streak',
                unlocked: true,
              ),
              _BadgeChip(
                icon: Icons.phonelink_off_rounded,
                label: '24h Detox',
                unlocked: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({
    required this.icon,
    required this.label,
    required this.unlocked,
  });

  final IconData icon;
  final String label;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(
        icon,
        size: 18,
        color: unlocked ? AppColors.warning : Colors.grey,
      ),
      label: Text(unlocked ? label : '$label (Locked)'),
    );
  }
}
