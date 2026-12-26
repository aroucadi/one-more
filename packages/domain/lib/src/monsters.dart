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
    final effectiveGP = goalPush.clamp(1, maxDailyGoalReps);
    final effectiveGL = goalPull.clamp(0, maxDailyGoalReps);
    final denom = effectiveGP + effectiveGL;
    if (denom <= 0) return 0;
    final clampedPush = pushReps.clamp(0, effectiveGP);
    final clampedPull = pullReps.clamp(0, effectiveGL);
    return (100 * (clampedPush + clampedPull)) ~/ denom;
  }

  /// Calculates total damage for a week (Monday to Sunday) given the week's [monday],
  /// the map of daily [logs], and optional [asOfDate].
  ///
  /// Invariants:
  /// - Iterates Monday through Sunday (`monday.addDays(0)` to `monday.addDays(6)`).
  /// - STRICT INVARIANT (§7.1): If `asOfDate != null && d.isAfter(asOfDate)`,
  ///   skip that date (contributes 0 damage).
  static int calculateWeekDamage({
    required CivilDate monday,
    required Map<CivilDate, DayLog> logs,
    CivilDate? asOfDate,
  }) {
    var totalDamage = 0;
    for (var i = 0; i < 7; i++) {
      final d = monday.addDays(i);
      if (asOfDate != null && d.isAfter(asOfDate)) {
        continue;
      }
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

  /// Returns whether a weekly monster is defeated given [totalWeekDamage].
  static bool isDefeated({required int totalWeekDamage}) =>
      totalWeekDamage >= maxHp;

  /// Backwards-compatible helper accepting an iterable of daily damages.
  static bool isWeekDefeated(Iterable<int> dayDamages) {
    var total = 0;
    for (final d in dayDamages) {
      total += d;
    }
    return isDefeated(totalWeekDamage: total);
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

/// Top-level convenience helper for monster defeat evaluation.
bool isDefeated({required int totalWeekDamage}) =>
    WeeklyMonster.isDefeated(totalWeekDamage: totalWeekDamage);
