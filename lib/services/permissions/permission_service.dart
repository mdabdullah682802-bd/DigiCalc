import 'package:flutter/services.dart';

class PermissionStatusSnapshot {
  const PermissionStatusSnapshot({
    required this.usageAccessGranted,
    required this.notificationsGranted,
    required this.batteryOptimizationIgnored,
  });

  final bool usageAccessGranted;
  final bool notificationsGranted;
  final bool batteryOptimizationIgnored;
}

/// Queries and opens Android runtime & special permissions safely.
class PermissionService {
  static const MethodChannel _usageChannel =
      MethodChannel('com.digicalc.app/usage');
  static const MethodChannel _permChannel =
      MethodChannel('com.digicalc.app/permissions');

  Future<PermissionStatusSnapshot> checkAll() async {
    bool usage = false;
    bool notifications = false;
    bool battery = false;

    try {
      usage = await _usageChannel.invokeMethod<bool>('hasUsagePermission') ?? false;
      notifications =
          await _permChannel.invokeMethod<bool>('hasNotificationPermission') ??
              false;
      battery = await _permChannel
              .invokeMethod<bool>('isBatteryOptimizationIgnored') ??
          false;
    } on PlatformException {
      // Graceful fallback.
    } on MissingPluginException {
      // Graceful fallback in unit tests.
    }

    return PermissionStatusSnapshot(
      usageAccessGranted: usage,
      notificationsGranted: notifications,
      batteryOptimizationIgnored: battery,
    );
  }

  Future<void> openUsageSettings() => _safeInvoke(_usageChannel, 'openUsageSettings');
  Future<void> openNotificationSettings() =>
      _safeInvoke(_permChannel, 'openNotificationSettings');
  Future<void> openBatterySettings() =>
      _safeInvoke(_permChannel, 'openBatteryOptimizationSettings');
  Future<void> openAccessibilitySettings() =>
      _safeInvoke(_permChannel, 'openAccessibilitySettings');

  Future<void> showFocusNotification({
    required String title,
    required String body,
  }) async {
    try {
      await _permChannel.invokeMethod<void>('showFocusNotification', {
        'title': title,
        'body': body,
      });
    } on PlatformException {
      // Ignore on unsupported platforms.
    } on MissingPluginException {
      // Ignore in tests.
    }
  }

  Future<void> _safeInvoke(MethodChannel channel, String method) async {
    try {
      await channel.invokeMethod<void>(method);
    } on PlatformException {
      // Ignore on unsupported platforms.
    } on MissingPluginException {
      // Ignore in tests.
    }
  }
}
