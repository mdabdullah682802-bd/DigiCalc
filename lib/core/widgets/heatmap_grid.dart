import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Visual 7x4 digital behaviour / study activity heatmap grid.
class HeatmapGrid extends StatelessWidget {
  const HeatmapGrid({
    required this.intensities,
    this.baseColor = AppColors.primary,
    super.key,
  });

  /// Values between 0.0 and 1.0.
  final List<double> intensities;
  final Color baseColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: days
              .map(
                (d) => Expanded(
                  child: Center(
                    child: Text(d, style: theme.textTheme.bodySmall),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: AppSpacing.xs),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
          ),
          itemCount: intensities.length,
          itemBuilder: (context, index) {
            final value = intensities[index].clamp(0.0, 1.0);
            final alpha = 0.12 + (value * 0.85);
            return Tooltip(
              message: 'Activity: ${(value * 100).round()}%',
              child: Container(
                decoration: BoxDecoration(
                  color: baseColor.withValues(alpha: alpha),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
