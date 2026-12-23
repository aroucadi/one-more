/// Pure Dart CivilDate representation immune to local timezone and DST offsets.
class CivilDate implements Comparable<CivilDate> {
  final int year;
  final int month;
  final int day;

  const CivilDate(this.year, this.month, this.day);

  /// Day index based on UTC epoch days.
  int get dayIndex =>
      DateTime.utc(year, month, day).millisecondsSinceEpoch ~/ 86400000;

  /// Number of days from this date to [other].
  int daysBetween(CivilDate other) => other.dayIndex - dayIndex;

  /// Returns a new [CivilDate] advanced by [days] using pure UTC calendar arithmetic.
  CivilDate addDays(int days) {
    final dt = DateTime.utc(year, month, day + days);
    return CivilDate(dt.year, dt.month, dt.day);
  }

  /// 1 = Monday, 7 = Sunday (ISO 8601).
  int get weekday => DateTime.utc(year, month, day).weekday;

  /// First day (Monday) of the week containing this date.
  CivilDate get startOfWeek => addDays(-(weekday - 1));

  /// Last day (Sunday) of the week containing this date.
  CivilDate get endOfWeek => addDays(7 - weekday);

  bool operator <(CivilDate other) => compareTo(other) < 0;
  bool operator <=(CivilDate other) => compareTo(other) <= 0;
  bool operator >(CivilDate other) => compareTo(other) > 0;
  bool operator >=(CivilDate other) => compareTo(other) >= 0;

  @override
  int compareTo(CivilDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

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
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}
