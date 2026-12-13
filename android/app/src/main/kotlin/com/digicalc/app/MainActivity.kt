package com.digicalc.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val usageChannel = "com.digicalc.app/usage"
    private val permissionsChannel = "com.digicalc.app/permissions"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            usageChannel,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "hasUsagePermission" ->
                    result.success(UsageStatsBridge.hasUsageAccessPermission(this))
                "openUsageSettings" -> {
                    UsageStatsBridge.openUsageAccessSettings(this)
                    result.success(true)
                }
                "getTodayAppUsage" ->
                    result.success(UsageStatsBridge.getTodayAppUsage(this))
                "getInstalledApps" ->
                    result.success(UsageStatsBridge.getInstalledApps(this))
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            permissionsChannel,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "hasNotificationPermission" ->
                    result.success(
                        PermissionAndNotificationBridge.hasNotificationPermission(this),
                    )
                "openNotificationSettings" -> {
                    PermissionAndNotificationBridge.openAppNotificationSettings(this)
                    result.success(true)
                }
                "isBatteryOptimizationIgnored" ->
                    result.success(
                        PermissionAndNotificationBridge.isBatteryOptimizationIgnored(this),
                    )
                "openBatteryOptimizationSettings" -> {
                    PermissionAndNotificationBridge.openBatteryOptimizationSettings(this)
                    result.success(true)
                }
                "openAccessibilitySettings" -> {
                    PermissionAndNotificationBridge.openAccessibilitySettings(this)
                    result.success(true)
                }
                "showFocusNotification" -> {
                    val title = call.argument<String>("title") ?: "DigiCalc Focus"
                    val body = call.argument<String>("body") ?: "Focus session updated."
                    PermissionAndNotificationBridge.showFocusNotification(this, title, body)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }
}
