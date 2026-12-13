import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/demo_data_badge.dart';
import '../../../core/widgets/progress_stat_bar.dart';
import '../../../data/models/wellbeing_demo_data.dart';

class AppAnalyticsScreen extends StatefulWidget {
  const AppAnalyticsScreen({super.key});

  @override
  State<AppAnalyticsScreen> createState() => _AppAnalyticsScreenState();
}

class _AppAnalyticsScreenState extends State<AppAnalyticsScreen> {
  String _selectedCategory = 'All';

  static const List<String> _categories = [
    'All',
    'Social Media',
    'Entertainment',
    'Education',
    'Productivity',
    'Gaming',
  ];

  @override
  Widget build(BuildContext context) {
    final apps = WellbeingDemoData.topApps.where((app) {
      return _selectedCategory == 'All' || app.category == _selectedCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Analytics'),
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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: FilterChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...apps.map(
            (app) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: app.color.withValues(alpha: 0.14),
                          child: Icon(app.icon, color: app.color),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                app.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '${app.category} · ${app.opens} opens today',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          DateTimeUtils.formatDurationMinutes(app.minutes),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ProgressStatBar(
                      label: 'Share of today\'s usage',
                      valueLabel:
                          '${((app.minutes / WellbeingDemoData.todayScreenMinutes) * 100).round()}%',
                      progress:
                          app.minutes / WellbeingDemoData.todayScreenMinutes,
                      color: app.color,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
