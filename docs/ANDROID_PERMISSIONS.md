# Android Permissions & Policy Compliance

DigiCalc requests only the permissions required for each feature:

1. **`PACKAGE_USAGE_STATS` (Usage Access)**:
   - Used via `UsageStatsManager` in `UsageStatsBridge.kt` to read foreground app usage.
   - Users must explicitly grant this in **Android Settings > Usage Access**.
   - If denied, DigiCalc displays clearly labeled Demo Data or local session metrics.
2. **`POST_NOTIFICATIONS` (Android 13+)**:
   - Used for Focus timer completions and Study reminders.
3. **Battery Optimization Exclusion (Optional)**:
   - Guides users to exclude DigiCalc if background timers are throttled by OEM battery savers.
4. **Accessibility Service (Optional, User-Initiated)**:
   - Only opened when the user explicitly configures distraction blocking. Includes clear in-app disclosure.
