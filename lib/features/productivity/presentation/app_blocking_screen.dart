import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_banner.dart';

class AppBlockingScreen extends StatefulWidget {
  const AppBlockingScreen({super.key});

  @override
  State<AppBlockingScreen> createState() => _AppBlockingScreenState();
}

class _AppBlockingScreenState extends State<AppBlockingScreen> {
  final Map<String, bool> _blockedApps = {
    'Instagram': true,
    'TikTok': true,
    'YouTube': false,
    'Reddit': false,
  };
  bool _blockDuringFocus = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('App Blocking & Limits')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          StatusBanner(
            title: 'Android Permission Required for Enforcement',
            message:
                'System-level app blocking on Android requires Usage Access and an explicit AccessibilityService disclosure. '
                'Native Kotlin enforcement is wired in Phase 4.',
            type: StatusBannerType.warning,
            actionLabel: 'Review Permissions',
            onAction: () => context.go('/setting/privacy'),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Block Selected Apps During Focus'),
              subtitle: const Text(
                'Automatically pause distracting apps when Pomodoro runs',
              ),
              value: _blockDuringFocus,
              onChanged: (v) => setState(() => _blockDuringFocus = v),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Distracting Apps List', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: _blockedApps.entries.map((entry) {
                return SwitchListTile(
                  secondary: const Icon(
                    Icons.app_blocking_outlined,
                    color: AppColors.error,
                  ),
                  title: Text(entry.key),
                  subtitle: Text(
                    entry.value ? 'Daily limit: 30m' : 'Unrestricted',
                  ),
                  value: entry.value,
                  onChanged: (v) =>
                      setState(() => _blockedApps[entry.key] = v),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
