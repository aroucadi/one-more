/// Pure Dart CivilDate representation immune to local timezone and DST offsets.
///
/// Represents a valid proleptic Gregorian calendar date in `[-999999, 999999]`.
/// Uses Howard Hinnant's O(1) zero-allocation integer algorithms and enforces
/// strict calendar validity in both debug and `--release` builds.
final class CivilDate implements Comparable<CivilDate> {
  /// Minimum supported proleptic Gregorian year.
  static const int minYear = -999999;

  /// Maximum supported proleptic Gregorian year.
  static const int maxYear = 999999;

  /// Minimum `dayIndex` (`-999999-01-01` relative to `1970-01-01 == 0`).
  static const int minDayIndex = -365961662;

  /// Maximum `dayIndex` (`999999-12-31` relative to `1970-01-01 == 0`).
  static const int maxDayIndex = 364522971;

  static final RegExp _isoPattern = RegExp(r'^([+-]?\d{4,6})-(\d{2})-(\d{2})$');

  final int year;
  final int month;
  final int day;

  /// Compile-time constant constructor with debug assertions.
  /// All arithmetic/comparison methods also enforce runtime validity in
  /// `--release` mode; prefer [CivilDate.validated] or [CivilDate.parse]
  /// at untrusted I/O boundaries.
  const CivilDate(this.year, this.month, this.day)
      : assert(
          year >= minYear && year <= maxYear,
          'year must be between $minYear and $maxYear',
        ),
        assert(month >= 1 && month <= 12, 'month must be between 1 and 12'),
        assert(
          day >= 1 &&
              day <=
                  (month == 2
                      ? ((year % 4 == 0 && (year % 100 != 0 || year % 400 == 0))
                          ? 29
                          : 28)
                      : ((month == 4 || month == 6 || month == 9 || month == 11)
                          ? 30
                          : 31)),
          'invalid day for given year and month',
        );

  /// Runtime-validated factory that throws [ArgumentError] in all build modes
  /// (including `--release`) if `(year, month, day)` is not a real date.
  factory CivilDate.validated(int year, int month, int day) {
    if (!isValidDate(year, month, day)) {
      throw ArgumentError('Invalid CivilDate($year, $month, $day)');
    }
    return CivilDate(year, month, day);
  }

  /// Extracts the user's local wall-clock calendar date.
  factory CivilDate.fromLocalDateTime(DateTime dt) {
    final local = dt.isUtc ? dt.toLocal() : dt;
    return CivilDate.validated(local.year, local.month, local.day);
  }

  /// Extracts the UTC calendar date.
  factory CivilDate.fromUtcDateTime(DateTime dt) {
    final utc = dt.isUtc ? dt : dt.toUtc();
    return CivilDate.validated(utc.year, utc.month, utc.day);
  }

  /// Reconstructs a [CivilDate] from its epoch [dayIndex] (`1970-01-01 == 0`)
  /// via Howard Hinnant's `civil_from_days` algorithm in O(1) integer math.
  factory CivilDate.fromDayIndex(int dayIndex) {
    if (dayIndex < minDayIndex || dayIndex > maxDayIndex) {
      throw RangeError.range(dayIndex, minDayIndex, maxDayIndex, 'dayIndex');
    }
    final z = dayIndex + 719468;
    final era = (z >= 0 ? z : z - 146096) ~/ 146097;
    final doe = z - era * 146097; // [0, 146096]
    final yoe =
        (doe - doe ~/ 1460 + doe ~/ 36524 - doe ~/ 146096) ~/ 365; // [0, 399]
    final y = yoe + era * 400;
    final doy = doe - (365 * yoe + yoe ~/ 4 - yoe ~/ 100); // [0, 365]
    final mp = (5 * doy + 2) ~/ 153; // [0, 11]
    final d = doy - (153 * mp + 2) ~/ 5 + 1; // [1, 31]
    final m = mp < 10 ? mp + 3 : mp - 9; // [1, 12]
    return CivilDate(y + (m <= 2 ? 1 : 0), m, d);
  }

  /// Parses strict ISO 8601 `YYYY-MM-DD` (or `±YYYYYY-MM-DD`), throwing
  /// [FormatException] if malformed or calendar-invalid (e.g., `2025-02-29`).
  factory CivilDate.parse(String input) {
    final parsed = tryParse(input);
    if (parsed == null) {
      throw FormatException('Invalid ISO CivilDate', input);
    }
    return parsed;
  }

  /// Parses strict ISO 8601 `YYYY-MM-DD`, returning `null` if invalid.
  static CivilDate? tryParse(String input) {
    final match = _isoPattern.firstMatch(input);
    if (match == null) return null;
    final yearStr = match.group(1)!;
    if (!yearStr.startsWith('+') &&
        !yearStr.startsWith('-') &&
        yearStr.length != 4) {
      return null;
    }
    if (yearStr == '-0000' || yearStr == '-00000' || yearStr == '-000000') {
      return null;
    }
    final y = int.tryParse(yearStr);
    final m = int.tryParse(match.group(2)!);
    final d = int.tryParse(match.group(3)!);
    if (y == null || m == null || d == null) return null;
    if (!isValidDate(y, m, d)) return null;
    return CivilDate(y, m, d);
  }

  /// Returns `true` iff [year] is a proleptic Gregorian leap year.
  static bool isLeapYear(int year) =>
      year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);

  /// Returns the exact number of days in [month] (`1..12`) of [year].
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
        throw RangeError.range(month, 1, 12, 'month');
    }
  }

  /// Returns `true` iff `(year, month, day)` is a valid supported civil date.
  static bool isValidDate(int year, int month, int day) {
    if (year < minYear || year > maxYear) return false;
    if (month < 1 || month > 12) return false;
    return day >= 1 && day <= daysInMonth(year, month);
  }

  void _ensureValid() {
    if (!isValidDate(year, month, day)) {
      throw StateError(
        'Invalid CivilDate($year, $month, $day) encountered in release mode',
      );
    }
  }

  /// Exact days since `1970-01-01` (`0`) computed via Howard Hinnant's
  /// `days_from_civil` in O(1) allocation-free integer arithmetic.
  int get dayIndex {
    _ensureValid();
    final adjY = year - (month <= 2 ? 1 : 0);
    final era = (adjY >= 0 ? adjY : adjY - 399) ~/ 400;
    final yoe = adjY - era * 400; // [0, 399]
    final doy =
        (153 * (month + (month > 2 ? -3 : 9)) + 2) ~/ 5 + day - 1; // [0, 365]
    final doe = yoe * 365 + yoe ~/ 4 - yoe ~/ 100 + doy; // [0, 146096]
    return era * 146097 + doe - 719468;
  }

  /// Signed calendar days from `this` to [other] (`other.dayIndex - dayIndex`).
  int daysBetween(CivilDate other) => other.dayIndex - dayIndex;

  /// Returns a new [CivilDate] offset by [days], throwing [RangeError] on
  /// overflow or out-of-bounds years.
  CivilDate addDays(int days) {
    final base = dayIndex;
    if (days > 0 && days > maxDayIndex - base) {
      throw RangeError('CivilDate.addDays($days) exceeds maxYear ($maxYear)');
    }
    if (days < 0 && days < minDayIndex - base) {
      throw RangeError('CivilDate.addDays($days) precedes minYear ($minYear)');
    }
    return CivilDate.fromDayIndex(base + days);
  }

  /// ISO 8601 day of week (`1 = Monday` ... `7 = Sunday`).
  int get weekday {
    final r = (dayIndex + 3) % 7;
    return (r < 0 ? r + 7 : r) + 1;
  }

  /// Monday of the ISO week containing this date.
  CivilDate get startOfWeek => addDays(1 - weekday);

  /// Sunday of the ISO week containing this date.
  CivilDate get endOfWeek => addDays(7 - weekday);

  @override
  int compareTo(CivilDate other) {
    _ensureValid();
    other._ensureValid();
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  bool operator <(CivilDate other) => compareTo(other) < 0;
  bool operator <=(CivilDate other) => compareTo(other) <= 0;
  bool operator >(CivilDate other) => compareTo(other) > 0;
  bool operator >=(CivilDate other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CivilDate &&
          year == other.year &&
          month == other.month &&
          day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() {
    final absYear = year.abs();
    final yearDigits =
        absYear > 9999 ? absYear.toString() : absYear.toString().padLeft(4, '0');
    final signedYear = year < 0
        ? '-$yearDigits'
        : (year > 9999 ? '+$yearDigits' : yearDigits);
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$signedYear-$m-$d';
  }
}
