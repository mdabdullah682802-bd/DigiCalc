import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Clean configuration layer for Firebase initialization.
///
/// When `google-services.json` / `firebase_options.dart` are not yet configured,
/// DigiCalc safely falls back to Local / Demo Mode without crashing or claiming
/// cloud synchronization is active.
class FirebaseConfig {
  FirebaseConfig._();

  static bool _initialized = false;
  static String? _statusMessage;

  static bool get isFirebaseAvailable => _initialized;
  static String get statusMessage =>
      _statusMessage ??
      'Running in Local Mode. Add google-services.json to enable Firebase sync.';

  static Future<void> initialize() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        _initialized = true;
        _statusMessage = 'Firebase connected.';
        return;
      }
      await Firebase.initializeApp();
      _initialized = true;
      _statusMessage = 'Firebase connected.';
    } catch (e) {
      _initialized = false;
      _statusMessage =
          'Firebase not configured on this build; using Local / Demo Mode.';
      debugPrint('DigiCalc Firebase init skipped: $e');
    }
  }
}
