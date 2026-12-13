/// Keys for lightweight key-value persistence in SharedPreferences.
class StorageKeys {
  StorageKeys._();

  static const String onboardingCompleted = 'onboarding_completed';
  static const String activeUserId = 'active_user_id';
  static const String isDemoMode = 'is_demo_mode';
  static const String themeMode = 'theme_mode'; // light | dark | system
  static const String accentColorHex = 'accent_color_hex';
  static const String fontScale = 'font_scale';
  static const String compactLayout = 'compact_layout';
  static const String reduceAnimations = 'reduce_animations';
  static const String languageCode = 'language_code'; // en | bn
}
