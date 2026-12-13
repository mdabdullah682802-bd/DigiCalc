import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/demo_data_badge.dart';
import '../../../core/widgets/progress_stat_bar.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/wellbeing_demo_data.dart';
import '../../authentication/application/auth_controller.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _selectedMood = 'Focused';
  String _reflectionNote = '';

  static const List<(String, IconData)> _moods = [
    ('Focused', Icons.bolt_rounded),
    ('Calm', Icons.spa_outlined),
    ('Tired', Icons.bedtime_outlined),
    ('Stressed', Icons.waves_rounded),
  ];

  void _openReflectionDialog() {
    final controller = TextEditingController(text: _reflectionNote);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Daily Reflection'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'What went well today? What distracted you?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              setState(() => _reflectionNote = controller.text.trim());
              Navigator.of(context).pop();
              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(content: Text('Daily reflection saved.')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showNotificationsSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notification Summary',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            const ListTile(
              leading: Icon(Icons.timer_outlined, color: AppColors.primary),
              title: Text('Focus Goal Reminder'),
              subtitle: Text('15m left to reach your 90m daily focus target.'),
            ),
            const ListTile(
              leading: Icon(Icons.school_outlined, color: AppColors.success),
              title: Text('Study Plan Check-in'),
              subtitle: Text('Evening revision scheduled at 7:00 PM.'),
            ),
            const ListTile(
              leading: Icon(Icons.insights_rounded, color: AppColors.warning),
              title: Text('Screen Time Alert'),
              subtitle: Text('You are 32m below your daily screen time cap.'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final theme = Theme.of(context);
    final now = DateTime.now();
    final screenRatio = WellbeingDemoData.todayScreenMinutes /
        WellbeingDemoData.dailyGoalMinutes;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // Header: Avatar, Greeting, Date, Notifications
            Row(
              children: [
                GestureDetector(
                  onTap: () => context.go('/setting/profile'),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      user?.initials ?? 'DC',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${DateTimeUtils.greetingForHour(now.hour)}, ${user?.fullName.split(' ').first ?? 'Explorer'}',
                        style: theme.textTheme.headlineSmall,
                      ),
                      Text(
                        DateTimeUtils.formatFullDate(now),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const DemoDataBadge(),
                IconButton(
                  onPressed: _showNotificationsSheet,
                  icon: const Icon(Icons.notifications_outlined),
                  tooltip: 'Notification Summary',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Screen Time Command Card
            AppCard(
              backgroundColor: AppColors.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Daily Screen Time',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Goal: ${DateTimeUtils.formatDurationMinutes(WellbeingDemoData.dailyGoalMinutes)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      SizedBox(
                        height: 88,
                        width: 88,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: screenRatio.clamp(0.0, 1.0),
                              strokeWidth: 8,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.2),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.accent,
                              ),
                            ),
                            Center(
                              child: Text(
                                '${(screenRatio * 100).round()}%',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateTimeUtils.formatDurationMinutes(
                                WellbeingDemoData.todayScreenMinutes,
                              ),
                              style: theme.textTheme.displaySmall?.copyWith(
                                color: Colors.white,
                                fontSize: 28,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Total app usage · ${DateTimeUtils.formatDurationMinutes(WellbeingDemoData.dailyGoalMinutes - WellbeingDemoData.todayScreenMinutes)} remaining under goal',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 4 Core Daily Metrics Grid
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Study Today',
                    value: DateTimeUtils.formatDurationMinutes(
                      WellbeingDemoData.todayStudyMinutes,
                    ),
                    icon: Icons.school_outlined,
                    color: AppColors.success,
                    onTap: () => context.go('/study'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _MetricTile(
                    label: 'Focus Today',
                    value: DateTimeUtils.formatDurationMinutes(
                      WellbeingDemoData.todayFocusMinutes,
                    ),
                    icon: Icons.timer_outlined,
                    color: AppColors.primary,
                    onTap: () => context.go('/productivity'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Productivity Score',
                    value: '${WellbeingDemoData.productivityScore}/100',
                    icon: Icons.auto_graph_rounded,
                    color: AppColors.accentDark,
                    onTap: () => context.go('/dashboard'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _MetricTile(
                    label: 'Daily Goals',
                    value: '${WellbeingDemoData.goalCompletionPercent}%',
                    icon: Icons.flag_outlined,
                    color: AppColors.warning,
                    onTap: () => context.go('/productivity/goals'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Quick Actions
            const SectionHeader(title: 'Quick Actions'),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _QuickActionChip(
                    icon: Icons.play_arrow_rounded,
                    label: 'Start Focus',
                    onTap: () => context.go('/productivity/focus'),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _QuickActionChip(
                    icon: Icons.timer_rounded,
                    label: 'Study Timer',
                    onTap: () => context.go('/study/timer'),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _QuickActionChip(
                    icon: Icons.add_task_rounded,
                    label: 'Tasks',
                    onTap: () => context.go('/productivity/tasks'),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _QuickActionChip(
                    icon: Icons.bar_chart_rounded,
                    label: 'Reports',
                    onTap: () => context.go('/dashboard/reports'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Active Session Status
            Row(
              children: [
                Expanded(
                  child: AppCard(
                    onTap: () => context.go('/productivity/focus'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Focus Session', style: theme.textTheme.labelMedium),
                        const SizedBox(height: 4),
                        Text('Ready · 25m', style: theme.textTheme.titleMedium),
                        Text('Tap to start', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppCard(
                    onTap: () => context.go('/study/timer'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Study Session', style: theme.textTheme.labelMedium),
                        const SizedBox(height: 4),
                        Text('Idle · Next: Math', style: theme.textTheme.titleMedium),
                        Text('Tap to begin', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Top 5 Most-Used Apps
            SectionHeader(
              title: 'Top 5 Most-Used Apps',
              actionLabel: 'See All',
              onAction: () => context.go('/dashboard/apps'),
            ),
            AppCard(
              child: Column(
                children: WellbeingDemoData.topApps.map((app) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ProgressStatBar(
                      label: '${app.name} (${app.category})',
                      valueLabel:
                          DateTimeUtils.formatDurationMinutes(app.minutes),
                      progress:
                          app.minutes / WellbeingDemoData.todayScreenMinutes,
                      color: app.color,
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Weekly Comparison Chart
            SectionHeader(
              title: 'Weekly Screen Time Comparison',
              actionLabel: 'Dashboard',
              onAction: () => context.go('/dashboard'),
            ),
            AppCard(
              child: SizedBox(
                height: 150,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: 5,
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                            final idx = value.toInt();
                            return Text(
                              idx >= 0 && idx < labels.length ? labels[idx] : '',
                              style: theme.textTheme.bodySmall,
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: List.generate(
                      WellbeingDemoData.weeklyScreenHours.length,
                      (index) => BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: WellbeingDemoData.weeklyScreenHours[index],
                            width: 14,
                            borderRadius: BorderRadius.circular(6),
                            color: index == 6
                                ? AppColors.accentDark
                                : AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Smart Digital Insights & Motivation
            const SectionHeader(title: 'Smart Digital Insights'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...WellbeingDemoData.smartInsights.map(
                    (insight) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              insight,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(),
                  Text(
                    '"Small consistent focus blocks beat occasional marathon sessions."',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Daily Check-in & Reflection
            SectionHeader(
              title: 'Daily Check-in & Reflection',
              actionLabel: 'Write Reflection',
              onAction: _openReflectionDialog,
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: _moods.map((mood) {
                      final selected = _selectedMood == mood.$1;
                      return ChoiceChip(
                        label: Text(mood.$1),
                        avatar: Icon(mood.$2, size: 16),
                        selected: selected,
                        onSelected: (_) {
                          setState(() => _selectedMood = mood.$1);
                        },
                      );
                    }).toList(),
                  ),
                  if (_reflectionNote.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Reflection: $_reflectionNote',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Daily Activity Timeline
            const SectionHeader(title: 'Daily Activity Timeline'),
            AppCard(
              child: Column(
                children: WellbeingDemoData.timeline.map((entry) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 6,
                      backgroundColor: entry.color,
                    ),
                    title: Text(entry.title, style: theme.textTheme.titleMedium),
                    subtitle: Text(entry.detail),
                    trailing: Text(entry.time, style: theme.textTheme.bodySmall),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: theme.textTheme.titleMedium),
                Text(
                  label,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: AppColors.primary),
      label: Text(label),
      onPressed: onTap,
    );
  }
}
