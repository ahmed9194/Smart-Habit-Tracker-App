/// Helpers that work with calendar days only (no time of day).
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// A day written as yyyy-MM-dd, the format stored in SQLite.
String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Moves [d] by [days] calendar days. Safe across daylight saving changes.
DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

const monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

String formatMinutes(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${m.toString().padLeft(2, '0')} ${h < 12 ? 'AM' : 'PM'}';
}
