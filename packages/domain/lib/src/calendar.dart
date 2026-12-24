import 'package:meta/meta.dart';

/// Immutable civil calendar date (YYYY-MM-DD).
///
/// Validates strict Gregorian date invariants (1970..9999) and provides
/// DST-safe integer day indexing isomorphic to [compareTo].
@immutable
class CivilDate implements Comparable<CivilDate> {
  final int year;
  final int month;
  final int day;

  /// Constructs an immutable [CivilDate] after validating strict Gregorian invariants.
  ///
  /// Throws [ArgumentError] if:
  /// - [year] is outside 1970..9999
  /// - [month] is outside 1..12
  /// - [day] is outside 1..daysInMonth(year, month)
  CivilDate(this.year, this.month, this.day) {
    _validateGregorian(year, month, day);
  }

  /// Validates year, month, and day against strict Gregorian rules.
  static void _validateGregorian(int y, int m, int d) {
    if (y < 1970 || y > 9999) {
      throw ArgumentError.value(y, 'year', 'Year must be in range 1970..9999');
    }
    if (m < 1 || m > 12) {
      throw ArgumentError.value(m, 'month', 'Month must be in range 1..12');
    }
    final maxDays = daysInMonth(y, m);
    if (d < 1 || d > maxDays) {
      throw ArgumentError.value(
        d,
        'day',
        'Day must be in range 1..$maxDays for year $y, month $m',
      );
    }
  }

  /// Returns true if [year] is a leap year in the Gregorian calendar.
  static bool isLeapYear(int year) {
    if (year % 4 != 0) return false;
    if (year % 100 != 0) return true;
    return year % 400 == 0;
  }

  /// Returns the number of days in [month] for [year].
  static int daysInMonth(int year, int month) {
    switch (month) {
      case 1:
      case 3:
      case 5:
      case 7:
      case 8:
      case 10:
      case 12:
        return 31;
      case 4:
      case 6:
      case 9:
      case 11:
        return 30;
      case 2:
        return isLeapYear(year) ? 29 : 28;
      default:
        return 0;
    }
  }

  static final RegExp _isoFormat = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Parses a strict ISO-8601 YYYY-MM-DD date string.
  ///
  /// Throws [ArgumentError] on invalid formats or non-existent dates.
  factory CivilDate.parse(String isoDate) {
    final match = _isoFormat.firstMatch(isoDate);
    if (match == null) {
      throw ArgumentError.value(
        isoDate,
        'isoDate',
        'Invalid date format. Expected strictly YYYY-MM-DD',
      );
    }
    final y = int.parse(match.group(1)!);
    final m = int.parse(match.group(2)!);
    final d = int.parse(match.group(3)!);
    return CivilDate(y, m, d);
  }

  /// Computes day index as integer number of days since Unix Epoch (1970-01-01).
  int get dayIndex =>
      DateTime.utc(year, month, day).millisecondsSinceEpoch ~/ 86400000;

  /// Days between this date and [other].
  ///
  /// Positive if [other] is after this date, negative if before.
  int daysBetween(CivilDate other) => other.dayIndex - dayIndex;

  /// Adds [days] to this CivilDate, safely calculated in UTC.
  ///
  /// Throws [ArgumentError] if [days] magnitude exceeds the valid calendar span
  /// (-2932896..2932896 days, preventing 64-bit Duration integer overflow)
  /// or if the resulting date falls outside 1970..9999.
  CivilDate addDays(int days) {
    if (days < -2932896 || days > 2932896) {
      throw ArgumentError.value(
        days,
        'days',
        'addDays magnitude exceeds valid calendar range (-2932896..2932896)',
      );
    }
    final dt = DateTime.utc(year, month, day).add(Duration(days: days));
    return CivilDate(dt.year, dt.month, dt.day);
  }

  /// Day of the week: 1 = Monday, 7 = Sunday (matching DateTime.monday..sunday).
  int get weekday => DateTime.utc(year, month, day).weekday;

  /// The ISO Monday corresponding to the start of this date's ISO week.
  ///
  /// Throws [RangeError] for dates in the initial partial epoch week
  /// (1970-01-01 through 1970-01-04) because the true ISO Monday (1969-12-29)
  /// precedes the supported 1970..9999 epoch range, preventing postcondition
  /// violations where a non-Monday date would be returned as an ISO Monday.
  CivilDate get startOfIsoWeek {
    final offset = -(weekday - 1);
    if (year == 1970 && month == 1 && day + offset < 1) {
      throw RangeError.value(
        this,
        'startOfIsoWeek',
        'ISO Monday for 1970-01-01..1970-01-04 (1969-12-29) precedes epoch year 1970.',
      );
    }
    return addDays(offset);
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
  int compareTo(CivilDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}

/// Helper function to get the ISO Monday of any [CivilDate].
///
/// Throws [RangeError] for dates 1970-01-01..1970-01-04 because their true
/// ISO Monday (1969-12-29) precedes epoch year 1970.
CivilDate mondayOf(CivilDate date) => date.startOfIsoWeek;
