import 'package:intl/intl.dart';

/// Date, time, and duration formatting helpers.
class DateTimeUtils {
  DateTimeUtils._();

  static String formatDurationMinutes(int totalMinutes) {
    if (totalMinutes < 0) return '0m';
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours == 0) return '${minutes}m';
    if (minutes == 0) return '${hours}h';
    return '${hours}h ${minutes}m';
  }

  static String formatFullDate(DateTime date) {
    return DateFormat('EEEE, MMM d, y').format(date);
  }

  static String formatDateKey(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String greetingForHour(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}
