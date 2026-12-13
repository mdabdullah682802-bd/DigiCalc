import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/demo_data_badge.dart';
import '../../../core/widgets/status_banner.dart';

class BehaviourInsightsScreen extends StatelessWidget {
  const BehaviourInsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Behaviour Insights'),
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
          const StatusBanner(
            title: 'Non-Clinical Wellbeing Guidance',
            message:
                'DigiCalc surfaces usage patterns and practical habits to support focus. It does not provide medical or clinical diagnoses.',
            type: StatusBannerType.info,
          ),
          const SizedBox(height: AppSpacing.md),
          _InsightCard(
            icon: Icons.nightlight_round,
            color: AppColors.primary,
            title: 'Late-Night Usage Pattern',
            description:
                '28 minutes of screen activity detected after 11:00 PM on 3 nights this week.',
            recommendation:
                'Recommendation: Schedule a Focus / Bedtime block starting at 10:45 PM.',
          ),
          const SizedBox(height: AppSpacing.sm),
          _InsightCard(
            icon: Icons.hourglass_top_rounded,
            color: AppColors.warning,
            title: 'Continuous Usage Alert',
            description:
                'Longest uninterrupted session was 52 minutes on Entertainment.',
            recommendation:
                'Recommendation: Enable a 30-minute break reminder.',
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Weekly Behaviour Summary',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '• Productive & Education usage: 42% of total screen time\n'
                  '• Social & Entertainment usage: 54% of total screen time\n'
                  '• Best focus day: Friday (2h 12m total screen time)',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.recommendation,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final String recommendation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: AppSpacing.xs),
              Text(title, style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(description, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            recommendation,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
