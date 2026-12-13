import 'package:intl/intl.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

enum DayPart { morning, afternoon, evening, night }

/// Times are saved in UTC and always shown in Israel time, whatever the device
/// is set to.
abstract final class IsraelTime {
  static final tz.Location _israel = () {
    tz_data.initializeTimeZones();
    return tz.getLocation('Asia/Jerusalem');
  }();

  static DateTime from(DateTime moment) => tz.TZDateTime.from(moment, _israel);

  static bool isSameDay(DateTime a, DateTime b) {
    final first = from(a), second = from(b);
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  /// See "Greeting by time" in PRD 5.
  static DayPart dayPart(DateTime moment) => switch (from(moment).hour) {
    >= 5 && < 12 => DayPart.morning,
    >= 12 && < 17 => DayPart.afternoon,
    >= 17 && < 21 => DayPart.evening,
    _ => DayPart.night,
  };

  static String time(DateTime moment) => _leftToRight('HH:mm', from(moment));

  static String dateAndTime(DateTime moment) =>
      _leftToRight('d.M.yyyy HH:mm', from(moment));

  /// For calendar dates, which have no time zone.
  static String calendarDate(DateTime date) => _leftToRight('d.M.yyyy', date);

  /// Keeps numbers in the right order inside Hebrew and Arabic text, using the
  /// invisible characters "left-to-right isolate" and "pop isolate".
  static String _leftToRight(String pattern, DateTime date) =>
      String.fromCharCode(0x2066) +
      DateFormat(pattern, 'en').format(date) +
      String.fromCharCode(0x2069);
}
