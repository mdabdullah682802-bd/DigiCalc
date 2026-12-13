import 'package:digicalc/core/utils/date_time_utils.dart';
import 'package:digicalc/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('rejects empty and malformed emails', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.email('user@domain'), isNotNull);
    });

    test('accepts valid emails', () {
      expect(Validators.email('student@university.edu'), isNull);
      expect(Validators.email('  alex.dev@example.com  '), isNull);
    });

    test('enforces password length and alphanumeric rules', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('short1'), isNotNull);
      expect(Validators.password('onlyletters'), isNotNull);
      expect(Validators.password('12345678'), isNotNull);
      expect(Validators.password('StrongPass1'), isNull);
    });

    test('confirms matching passwords', () {
      expect(Validators.confirmPassword('Abc12345', 'Abc12346'), isNotNull);
      expect(Validators.confirmPassword('Abc12345', 'Abc12345'), isNull);
    });
  });

  group('DateTimeUtils', () {
    test('formats duration minutes accurately', () {
      expect(DateTimeUtils.formatDurationMinutes(0), '0m');
      expect(DateTimeUtils.formatDurationMinutes(45), '45m');
      expect(DateTimeUtils.formatDurationMinutes(60), '1h');
      expect(DateTimeUtils.formatDurationMinutes(135), '2h 15m');
    });

    test('returns appropriate greeting for hour of day', () {
      expect(DateTimeUtils.greetingForHour(8), 'Good morning');
      expect(DateTimeUtils.greetingForHour(14), 'Good afternoon');
      expect(DateTimeUtils.greetingForHour(20), 'Good evening');
    });
  });
}
