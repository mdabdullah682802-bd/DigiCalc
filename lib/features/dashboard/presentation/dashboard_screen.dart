import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/demo_data_badge.dart';
import '../../../core/widgets/heatmap_grid.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/wellbeing_demo_data.dart';

enum AnalyticsPeriod { daily, weekly, monthly, yearly }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  AnalyticsPeriod _period = AnalyticsPeriod.weekly;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final (String headlineValue, String averageLabel, String peakInfo) =
        switch (_period) {
      AnalyticsPeriod.daily => (
          '2h 28m',
          'Today total · 53 app opens',
          'Peak window: 8 PM – 9 PM',
        ),
      AnalyticsPeriod.weekly => (
          '20h 36m',
          'Avg 2h 56m / day',
          'Most active: Saturday (4.0h) · Least: Friday (2.2h)',
        ),
      AnalyticsPeriod.monthly => (
          '84h 12m',
          'Avg 2h 48m / day',
          'Down 11% vs previous month',
        ),
      AnalyticsPeriod.yearly => (
          '982h',
          'Avg 2h 41m / day',
          'Most productive quarter: Q3',
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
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
          SegmentedButton<AnalyticsPeriod>(
            segments: const [
              ButtonSegment(value: AnalyticsPeriod.daily, label: Text('Daily')),
              ButtonSegment(value: AnalyticsPeriod.weekly, label: Text('Weekly')),
              ButtonSegment(
                value: AnalyticsPeriod.monthly,
                label: Text('Monthly'),
              ),
              ButtonSegment(value: AnalyticsPeriod.yearly, label: Text('Yearly')),
            ],
            selected: {_period},
            onSelectionChanged: (value) => setState(() => _period = value.first),
          ),
          const SizedBox(height: AppSpacing.md),

          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Screen Time Overview', style: theme.textTheme.labelMedium),
                const SizedBox(height: 4),
                Text(headlineValue, style: theme.textTheme.displaySmall),
                Text(averageLabel, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  peakInfo,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 170,
                  child: _period == AnalyticsPeriod.monthly
                      ? LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                            titlesData: const FlTitlesData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                isCurved: true,
                                color: AppColors.primary,
                                barWidth: 3,
                                spots: List.generate(
                                  WellbeingDemoData.monthlyTrendHours.length,
                                  (i) => FlSpot(
                                    i.toDouble(),
                                    WellbeingDemoData.monthlyTrendHours[i],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : BarChart(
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
                                  getTitlesWidget: (v, _) {
                                    const days = [
                                      'Mon',
                                      'Tue',
                                      'Wed',
                                      'Thu',
                                      'Fri',
                                      'Sat',
                                      'Sun',
                                    ];
                                    final idx = v.toInt();
                                    return Text(
                                      idx >= 0 && idx < days.length
                                          ? days[idx]
                                          : '',
                                      style: theme.textTheme.bodySmall,
                                    );
                                  },
                                ),
                              ),
                            ),
                            barGroups: List.generate(
                              WellbeingDemoData.weeklyScreenHours.length,
                              (i) => BarChartGroupData(
                                x: i,
                                barRods: [
                                  BarChartRodData(
                                    toY: WellbeingDemoData.weeklyScreenHours[i],
                                    width: 16,
                                    borderRadius: BorderRadius.circular(6),
                                    color: AppColors.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          const SectionHeader(
            title: 'Digital Behaviour Heatmap',
            subtitle: 'Last 28 days activity intensity',
          ),
          const AppCard(
            child: HeatmapGrid(intensities: WellbeingDemoData.heatmap28Days),
          ),
          const SizedBox(height: AppSpacing.md),

          const SectionHeader(title: 'Detailed Analytics & Reports'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.apps_rounded,
                    color: AppColors.primary,
                  ),
                  title: const Text('Application Analytics'),
                  subtitle: const Text(
                    'Installed apps, categories, opens & comparisons',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/dashboard/apps'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.psychology_outlined,
                    color: AppColors.warning,
                  ),
                  title: const Text('Digital Behaviour Insights'),
                  subtitle: const Text(
                    'Late-night alerts, overuse patterns & tips',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/dashboard/insights'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.picture_as_pdf_outlined,
                    color: AppColors.success,
                  ),
                  title: const Text('Reports & Export'),
                  subtitle: const Text('Daily, weekly, monthly, PDF & CSV'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/dashboard/reports'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
