import 'calendar.dart';
import 'progression.dart';

/// Weekly monster encounter mechanics and damage calculations.
abstract final class WeeklyMonster {
  /// Maximum monster hitpoints in Milestone 1.
  static const int maxHp = 400;

  /// Maximum damage dealt on a single calendar day.
  static const int maxDayDamage = 100;

  /// Pure formula for calculating daily damage to the weekly boss:
  /// `floor(100 * (min(push, goalPush) + min(pull, goalPull)) / (goalPush + goalPull))`
  static int calculateDayDamage({
    required int pushReps,
    required int pullReps,
    required int goalPush,
    required int goalPull,
  }) {
    final clampedGoalPush = goalPush.clamp(1, maxDailyGoalReps);
    final clampedGoalPull = goalPull.clamp(0, maxDailyGoalReps);

    final actualPush = pushReps.clamp(0, clampedGoalPush);
    final actualPull = pullReps.clamp(0, clampedGoalPull);

    final totalActual = actualPush + actualPull;
    final totalGoal = clampedGoalPush + clampedGoalPull;

    if (totalGoal <= 0) return 0;

    final damage = (100 * totalActual) ~/ totalGoal;
    return damage.clamp(0, maxDayDamage);
  }

  /// Calculates the cumulative weekly damage for an ISO Monday week.
  ///
  /// Throws [ArgumentError] if [monday] is not an ISO Monday (weekday == 1)
  /// or if [logs] contains duplicate [DayLog.date] entries.
  /// Safe across Gregorian boundaries up to 9999-12-27.
  static int calculateWeekDamage({
    required CivilDate monday,
    required Iterable<DayLog> logs,
    CivilDate? asOfDate,
  }) {
    if (monday.weekday != DateTime.monday) {
      throw ArgumentError.value(
        monday,
        'monday',
        'Date must be an ISO Monday (weekday == 1).',
      );
    }

    final seenDates = <CivilDate>{};
    var totalDamage = 0;
    for (final log in logs) {
      if (!seenDates.add(log.date)) {
        throw ArgumentError.value(
          log.date,
          'logs',
          'Duplicate DayLog date detected; merge day logs before week aggregation.',
        );
      }

      if (asOfDate != null && log.date.compareTo(asOfDate) > 0) {
        continue;
      }

      final offset = monday.daysBetween(log.date);
      if (offset >= 0 && offset <= 6) {
        totalDamage += calculateDayDamage(
          pushReps: log.totalPushReps,
          pullReps: log.totalPullReps,
          goalPush: log.goalPush,
          goalPull: log.goalPull,
        );
      }
    }

    return totalDamage.clamp(0, maxHp);
  }

  /// Validates each day damage in [0, maxDayDamage] across at most 7 ISO days,
  /// enforcing the §7.6 4-day anti-binge invariant and preventing Dart VM int64
  /// wraparound divergence against dart2js.
  static bool isWeekDefeated(Iterable<int> dayDamages) {
    var count = 0;
    var total = 0;
    for (final d in dayDamages) {
      count++;
      if (count > 7) {
        throw ArgumentError.value(
          count,
          'dayDamages',
          'An ISO week contains at most 7 day damage entries.',
        );
      }
      if (d < 0 || d > maxDayDamage) {
        throw RangeError.range(d, 0, maxDayDamage, 'dayDamages');
      }
      total += d;
    }
    return total >= maxHp;
  }
}

/// Standalone pure calculation helper mirroring [WeeklyMonster.calculateDayDamage].
int calculateDayDamage({
  required int pushReps,
  required int pullReps,
  required int goalPush,
  required int goalPull,
}) =>
    WeeklyMonster.calculateDayDamage(
      pushReps: pushReps,
      pullReps: pullReps,
      goalPush: goalPush,
      goalPull: goalPull,
    );
