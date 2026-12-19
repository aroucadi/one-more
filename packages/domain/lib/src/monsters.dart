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
  /// effectiveGP = max(1, goalPush)
  /// effectiveGL = max(0, goalPull)
  /// denom = effectiveGP + effectiveGL
  /// damage = denom <= 0 ? 0 : (100 * (min(pushReps, effectiveGP) + min(pullReps, effectiveGL))) ~/ denom
  /// ```
  static int calculateDayDamage({
    required int pushReps,
    required int pullReps,
    required int goalPush,
    required int goalPull,
  }) {
    final effectiveGP = max(1, goalPush);
    final effectiveGL = max(0, goalPull);
    final denom = effectiveGP + effectiveGL;
    if (denom <= 0) return 0;
    final clampedPush = max(0, min(pushReps, effectiveGP));
    final clampedPull = max(0, min(pullReps, effectiveGL));
    return (100 * (clampedPush + clampedPull)) ~/ denom;
  }

  /// Calculates total damage for a week (Monday to Sunday) up to [asOfDate].
  ///
  /// Logs strictly after [asOfDate] or outside the Monday..Sunday window
  /// containing [weekReferenceDate] are ignored.
  static int calculateWeekDamage({
    required Map<CivilDate, DayLog> logs,
    required CivilDate weekReferenceDate,
    required CivilDate asOfDate,
  }) {
    final monday = weekReferenceDate.addDays(-(weekReferenceDate.weekday - 1));
    var totalDamage = 0;
    for (var i = 0; i < 7; i++) {
      final d = monday.addDays(i);
      if (d.compareTo(asOfDate) > 0) continue;
      final log = logs[d];
      if (log == null) continue;
      totalDamage += calculateDayDamage(
        pushReps: log.totalPushReps,
        pullReps: log.totalPullReps,
        goalPush: log.goalPush,
        goalPull: log.goalPull,
      );
    }
    return totalDamage;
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
