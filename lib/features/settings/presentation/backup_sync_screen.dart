import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../services/backup/cloud_sync_service.dart';
import '../../../services/firebase/firebase_config.dart';
import '../../authentication/application/auth_controller.dart';

class BackupSyncScreen extends ConsumerStatefulWidget {
  const BackupSyncScreen({super.key});

  @override
  ConsumerState<BackupSyncScreen> createState() => _BackupSyncScreenState();
}

class _BackupSyncScreenState extends ConsumerState<BackupSyncScreen> {
  bool _autoBackup = false;
  bool _syncing = false;
  String? _lastSyncText;

  Future<void> _runManualSync() async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;

    setState(() => _syncing = true);
    final service = CloudSyncService(ref.read(databaseHelperProvider));
    final result = await service.syncUserData(
      userId: user.id,
      isDemoAccount: user.isDemoAccount,
    );

    if (!mounted) return;
    setState(() {
      _syncing = false;
      switch (result) {
        case Success(:final data):
          _lastSyncText = 'Last synced at ${data.toLocal()}';
        case Failure(:final message):
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = FirebaseConfig.isFirebaseAvailable;

    return Scaffold(
      appBar: AppBar(title: const Text('Backup & Sync')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          StatusBanner(
            title: isConnected ? 'Cloud Sync Ready' : 'Offline SQLite Storage',
            message: FirebaseConfig.statusMessage,
            type: isConnected
                ? StatusBannerType.success
                : StatusBannerType.info,
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Automatic Cloud Backup'),
                  subtitle: const Text('Sync when connected to Wi-Fi'),
                  value: _autoBackup,
                  onChanged: isConnected
                      ? (v) => setState(() => _autoBackup = v)
                      : null,
                ),
                if (_lastSyncText != null) ...[
                  Text(
                    _lastSyncText!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                AppButton(
                  label: 'Run Manual Backup',
                  icon: Icons.cloud_upload_outlined,
                  isLoading: _syncing,
                  onPressed: _runManualSync,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
