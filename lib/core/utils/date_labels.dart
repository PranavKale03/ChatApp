import 'package:material_ui/material_ui.dart';

/// Whole calendar days from [date] to [now], ignoring the time of day.
int daysBetween(DateTime date, DateTime now) => DateTime.utc(
  now.year,
  now.month,
  now.day,
).difference(DateTime.utc(date.year, date.month, date.day)).inDays;

/// Dates written the way the person's phone is set up to write them.
extension DateLabels on BuildContext {
  MaterialLocalizations get _format => MaterialLocalizations.of(this);

  String timeLabel(DateTime date) => _format.formatTimeOfDay(
    TimeOfDay.fromDateTime(date),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(this),
  );

  String dayLabel(DateTime date) {
    final now = DateTime.now();
    return switch (daysBetween(date, now)) {
      0 => 'Today',
      1 => 'Yesterday',
      _ when date.year == now.year => _format.formatShortMonthDay(date),
      _ => _format.formatShortDate(date),
    };
  }

  /// Short enough for the edge of a list row.
  String listLabel(DateTime date) =>
      daysBetween(date, DateTime.now()) == 0 ? timeLabel(date) : dayLabel(date);

  /// Reads naturally after a verb, as in "Sent today at 9:47 AM".
  String momentLabel(DateTime date) {
    final day = dayLabel(date);
    final isRecent = daysBetween(date, DateTime.now()) <= 1;
    return '${isRecent ? day.toLowerCase() : day} at ${timeLabel(date)}';
  }

  String lastSeenLabel(DateTime? date) =>
      date == null ? 'Offline' : 'Last seen ${momentLabel(date)}';
}
