import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';

class DetoxScreen extends StatefulWidget {
  const DetoxScreen({super.key});

  @override
  State<DetoxScreen> createState() => _DetoxScreenState();
}

class _DetoxScreenState extends State<DetoxScreen> {
  int _selectedHours = 3;
  bool _activeChallenge = false;

  static const List<int> _durations = [1, 3, 6, 12, 24];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Digital Detox')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _activeChallenge
                      ? 'Detox Active: $_selectedHours-Hour Challenge'
                      : 'Choose Detox Duration',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: _durations.map((h) {
                    return ChoiceChip(
                      label: Text('${h}h'),
                      selected: _selectedHours == h,
                      onSelected: _activeChallenge
                          ? null
                          : (_) => setState(() => _selectedHours = h),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: _activeChallenge
                      ? 'End Detox Challenge'
                      : 'Start $_selectedHours-Hour Detox',
                  variant: _activeChallenge
                      ? AppButtonVariant.danger
                      : AppButtonVariant.primary,
                  icon: Icons.phonelink_off_rounded,
                  onPressed: () {
                    setState(() => _activeChallenge = !_activeChallenge);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          _activeChallenge
                              ? '$_selectedHours-hour Digital Detox started.'
                              : 'Digital Detox completed.',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Detox History', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          const AppCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.check_circle_outline, color: AppColors.success),
              title: Text('3-Hour Evening Detox'),
              subtitle: Text('Completed · +50 XP earned'),
            ),
          ),
        ],
      ),
    );
  }
}
