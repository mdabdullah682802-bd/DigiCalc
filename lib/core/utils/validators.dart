/// Form and domain input validators.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Password is required.';
    }
    if (raw.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    if (!raw.contains(RegExp(r'[A-Za-z]')) ||
        !raw.contains(RegExp(r'[0-9]'))) {
      return 'Password must include both letters and numbers.';
    }
    return null;
  }

  static String? requiredText(String? value, {String fieldName = 'This field'}) {
    if ((value?.trim() ?? '').isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    if ((value ?? '').isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != originalPassword) {
      return 'Passwords do not match.';
    }
    return null;
  }
}
