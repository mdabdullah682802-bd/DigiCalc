# DigiCalc

**DigiCalc** is an international-standard Android Digital Wellbeing, Screen Time Management, Productivity, Focus, Habit Tracking, and Smart Study Management application built with **Flutter**, **Kotlin**, and **Firebase**.

## Architecture

- **Presentation & State**: Flutter (Material 3) + Riverpod + GoRouter (`StatefulShellRoute.indexedStack` across 5 tabs: Home, Dashboard, Productivity, Study, Setting)
- **Local Persistence**: SQLite (`sqflite`) + `shared_preferences` for full offline-first operation
- **Native Android**: Kotlin integration (`UsageStatsManager`, permission checks, notification channels)
- **Cloud Backend**: Firebase (Auth, Firestore, Storage, Messaging, Analytics, Crashlytics) with an explicit Local/Demo mode when Firebase credentials are not configured

## Getting Started

1. Install **Flutter SDK** (`>=3.4.0`), **Java 17**, and **Android SDK**.
2. Clone the repository and fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run tests and static analysis:
   ```bash
   flutter analyze
   flutter test
   ```
4. Run on an Android device or emulator:
   ```bash
   flutter run
   ```

## Firebase Configuration (Optional for Local Mode)

DigiCalc runs out of the box in **Local / Demo Mode** without Firebase credentials. To enable cloud synchronization:

1. Create a Firebase project and add an Android app (`com.digicalc.app`).
2. Download `google-services.json` into `android/app/google-services.json` (ignored by Git).
3. Run `flutterfire configure` to generate `lib/firebase_options.dart` (ignored by Git).
4. Deploy the Firestore security rules (see `docs/FIREBASE_SETUP.md` in later phases).

## CI/CD

GitHub Actions (`.github/workflows/android-build.yml`) automatically runs `dart format`, `flutter analyze`, `flutter test`, and builds the Android APK on every push and pull request.
