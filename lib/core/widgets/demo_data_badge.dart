import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Compact badge clearly indicating whether displayed metrics are Demo Data.
class DemoDataBadge extends StatelessWidget {
  const DemoDataBadge({this.label = 'Demo Data', super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.secondary.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          fontSize: 11,
          color: theme.colorScheme.secondary,
        ),
      ),
    );
  }
}
