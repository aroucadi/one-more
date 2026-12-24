import 'dart:math';

import 'calendar.dart';
import 'progression.dart';

/// Weekly monster encounter mechanics.
class WeeklyMonster {
  /// Maximum HP required to defeat a weekly monster (Monday through Sunday).
  static const int maxHp = 400;

  /// Calculates daily damage dealt to the weekly monster based on reps and goals.
  ///
  /// Formula:
  /// ```
  /// effectiveGP = goalPush.clamp(1, maxDailyGoalReps)
  /// effectiveGL = goalPull.clamp(0, maxDailyGoalReps)
  /// denom = effectiveGP + effectiveGL
  /// damage = denom <= 0 ? 0 : (100 * (clampedPush + clampedPull)) ~/ denom
  /// ```
  static int calculateDayDamage({
    required int pushReps,
    required int pullReps,
    required int goalPush,
    required int goalPull,
  }) {
    final effectiveGP = goalPush.clamp(1, maxDailyGoalReps);
    final effectiveGL = goalPull.clamp(0, maxDailyGoalReps);
    final denom = effectiveGP + effectiveGL;
    if (denom <= 0) return 0;
    final clampedPush = pushReps.clamp(0, effectiveGP);
    final clampedPull = pullReps.clamp(0, effectiveGL);
    return (100 * (clampedPush + clampedPull)) ~/ denom;
  }

  /// Calculates total damage for a week (Monday to Sunday) given the week's [monday]
  /// and the collection of daily [logs].
  ///
  /// If [asOfDate] is provided, only days on or before [asOfDate] are included in the calculation.
  ///
  /// Invariants:
  /// - [monday] must be an ISO Monday (`monday.weekday == 1`), otherwise throws [ArgumentError].
  /// - Ignores logs outside the 7-day Monday..Sunday window.
  /// - Total weekly damage is capped at [maxHp] (400 HP).
  static int calculateWeekDamage({
    required CivilDate monday,
    required Iterable<DayLog> logs,
    CivilDate? asOfDate,
  }) {
    if (monday.weekday != DateTime.monday) {
      throw ArgumentError.value(
        monday,
        'monday',
        'Reference date must be an ISO Monday (weekday == 1)',
      );
    }

    final sunday = monday.addDays(6);
    final dayLogsByDate = <CivilDate, DayLog>{};
    for (final log in logs) {
      if (log.date.compareTo(monday) >= 0 && log.date.compareTo(sunday) <= 0) {
        dayLogsByDate[log.date] = log;
      }
    }

    var totalDamage = 0;
    for (var i = 0; i < 7; i++) {
      final d = monday.addDays(i);
      if (asOfDate != null && d.compareTo(asOfDate) > 0) continue;
      final log = dayLogsByDate[d];
      if (log == null) continue;
      totalDamage += calculateDayDamage(
        pushReps: log.totalPushReps,
        pullReps: log.totalPullReps,
        goalPush: log.goalPush,
        goalPull: log.goalPull,
      );
    }

    return min(maxHp, totalDamage);
  }

  /// Returns whether a list of daily damages defeats the weekly monster.
  static bool isWeekDefeated(Iterable<int> dayDamages) {
    var total = 0;
    for (final d in dayDamages) {
      total += d;
    }
    return total >= maxHp;
  }
}

/// Top-level convenience function matching the specification formula.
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
