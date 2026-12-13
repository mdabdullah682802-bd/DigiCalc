import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../services/permissions/permission_service.dart';

class PrivacyPermissionsScreen extends StatefulWidget {
  const PrivacyPermissionsScreen({super.key});

  @override
  State<PrivacyPermissionsScreen> createState() =>
      _PrivacyPermissionsScreenState();
}

class _PrivacyPermissionsScreenState extends State<PrivacyPermissionsScreen> {
  final PermissionService _permissionService = PermissionService();
  PermissionStatusSnapshot _status = const PermissionStatusSnapshot(
    usageAccessGranted: false,
    notificationsGranted: false,
    batteryOptimizationIgnored: false,
  );
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    setState(() => _loading = true);
    final snapshot = await _permissionService.checkAll();
    if (!mounted) return;
    setState(() {
      _status = snapshot;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Permissions'),
        actions: [
          IconButton(
            onPressed: _refreshStatus,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Permission Status',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const StatusBanner(
            title: 'Permission Transparency',
            message:
                'DigiCalc only requests Android permissions required for the feature you enable. '
                'Tap any item below to open the corresponding Android system setting.',
            type: StatusBannerType.info,
          ),
          const SizedBox(height: AppSpacing.md),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: CircularProgressIndicator(),
              ),
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.query_stats_rounded,
                      color: _status.usageAccessGranted
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                    title: const Text('Usage Access (UsageStatsManager)'),
                    subtitle: Text(
                      _status.usageAccessGranted
                          ? 'Granted · Live screen time active'
                          : 'Not granted · Tap to open Android Usage Access',
                    ),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: _permissionService.openUsageSettings,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.notifications_active_outlined,
                      color: _status.notificationsGranted
                          ? AppColors.success
                          : AppColors.info,
                    ),
                    title: const Text('Notification Permission'),
                    subtitle: Text(
                      _status.notificationsGranted
                          ? 'Granted'
                          : 'Tap to manage Android notification settings',
                    ),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: _permissionService.openNotificationSettings,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.accessibility_new_rounded,
                      color: AppColors.primary,
                    ),
                    title: const Text('Accessibility Service (Optional)'),
                    subtitle: const Text(
                      'Used only when you enable app blocking',
                    ),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: _permissionService.openAccessibilitySettings,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.battery_saver_outlined,
                      color: _status.batteryOptimizationIgnored
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                    title: const Text('Battery Optimization Guidance'),
                    subtitle: Text(
                      _status.batteryOptimizationIgnored
                          ? 'Excluded from battery restrictions'
                          : 'Tap to allow reliable background timers',
                    ),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: _permissionService.openBatterySettings,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
