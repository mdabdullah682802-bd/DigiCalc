import 'package:flutter/services.dart';

class NativeAppUsage {
  const NativeAppUsage({
    required this.packageName,
    required this.appName,
    required this.minutes,
  });

  final String packageName;
  final String appName;
  final int minutes;

  factory NativeAppUsage.fromMap(Map<Object?, Object?> map) {
    return NativeAppUsage(
      packageName: map['packageName'] as String? ?? '',
      appName: map['appName'] as String? ?? 'Unknown App',
      minutes: map['minutes'] as int? ?? 0,
    );
  }
}

/// Bridges Flutter to Android `UsageStatsManager` via MethodChannel.
class AndroidUsageService {
  static const MethodChannel _channel = MethodChannel('com.digicalc.app/usage');

  Future<bool> hasUsagePermission() async {
    try {
      return await _channel.invokeMethod<bool>('hasUsagePermission') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> openUsageSettings() async {
    try {
      await _channel.invokeMethod<void>('openUsageSettings');
    } on PlatformException {
      // Unsupported on non-Android platforms.
    } on MissingPluginException {
      // Ignored in test environment.
    }
  }

  Future<List<NativeAppUsage>> getTodayAppUsage() async {
    try {
      final raw = await _channel.invokeMethod<List<Object?>>('getTodayAppUsage');
      if (raw == null) return [];
      return raw
          .whereType<Map<Object?, Object?>>()
          .map(NativeAppUsage.fromMap)
          .toList();
    } on PlatformException {
      return [];
    } on MissingPluginException {
      return [];
    }
  }
}
