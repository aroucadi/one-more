/// Immutable civil calendar date (YYYY-MM-DD).
///
/// Designed to be pure, deterministic, and DST-safe by computing day indices
/// and date offsets using UTC DateTime calculations.
class CivilDate implements Comparable<CivilDate> {
  final int year;
  final int month;
  final int day;

  const CivilDate(this.year, this.month, this.day);

  /// Computes day index as integer number of days since Unix Epoch (1970-01-01).
  int get dayIndex =>
      DateTime.utc(year, month, day).millisecondsSinceEpoch ~/ 86400000;

  /// Days between this date and [other].
  ///
  /// Positive if [other] is after this date, negative if before.
  int daysBetween(CivilDate other) => other.dayIndex - dayIndex;

  /// Adds [days] to this CivilDate, safely calculated in UTC.
  CivilDate addDays(int days) {
    final dt = DateTime.utc(year, month, day).add(Duration(days: days));
    return CivilDate(dt.year, dt.month, dt.day);
  }

  /// Day of the week: 1 = Monday, 7 = Sunday (matching DateTime.monday..sunday).
  int get weekday => DateTime.utc(year, month, day).weekday;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CivilDate &&
          runtimeType == other.runtimeType &&
          year == other.year &&
          month == other.month &&
          day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  int compareTo(CivilDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}
