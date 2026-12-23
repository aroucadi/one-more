import 'dart:math' as math;

import 'calendar.dart';
import 'progression.dart';

/// Weekly monster state evaluated for a Monday-through-Sunday week.
final class WeeklyMonster {
  static const int maxHp = 400;

  final CivilDate weekStart;
  final CivilDate weekEnd;
  final int totalWeekDamage;

  const WeeklyMonster({
    required this.weekStart,
    required this.weekEnd,
    required this.totalWeekDamage,
  });

  bool get isDefeated => totalWeekDamage >= maxHp;

  int get remainingHp => math.max(0, maxHp - totalWeekDamage);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeeklyMonster &&
          runtimeType == other.runtimeType &&
          weekStart == other.weekStart &&
          weekEnd == other.weekEnd &&
          totalWeekDamage == other.totalWeekDamage;

  @override
  int get hashCode => Object.hash(weekStart, weekEnd, totalWeekDamage);

  @override
  String toString() =>
      'WeeklyMonster($weekStart..$weekEnd, damage=$totalWeekDamage/$maxHp, defeated=$isDefeated)';
}

/// Calculates daily monster damage:
/// (100 * (min(pushReps, max(1, goalPush)) + min(pullReps, max(0, goalPull))))
/// ~/ (max(1, goalPush) + max(0, goalPull))
int calculateDayDamage({
  required int pushReps,
  required int pullReps,
  required int goalPush,
  required int goalPull,
}) {
  final effectiveGP = math.max(1, goalPush);
  final effectiveGL = math.max(0, goalPull);
  final denom = effectiveGP + effectiveGL;
  if (denom <= 0) return 0;

  final safePush = math.max(0, pushReps);
  final safePull = math.max(0, pullReps);

  return (100 *
          (math.min(safePush, effectiveGP) +
              math.min(safePull, effectiveGL))) ~/
      denom;
}

/// Evaluates the weekly monster for the Monday-through-Sunday week containing [weekOf] (or [asOfDate] if omitted).
/// Any logs dated strictly after [asOfDate] are ignored.
WeeklyMonster evaluateWeeklyMonster({
  required Map<CivilDate, DayLog> logs,
  required CivilDate asOfDate,
  CivilDate? weekOf,
}) {
  final anchor = weekOf ?? asOfDate;
  final weekStart = anchor.startOfWeek;
  final weekEnd = anchor.endOfWeek;

  var totalDamage = 0;
  for (var i = 0; i < 7; i++) {
    final d = weekStart.addDays(i);
    if (d.compareTo(asOfDate) > 0) continue;

    final log = logs[d];
    if (log == null) continue;
    if (log.date.compareTo(asOfDate) > 0) continue;

    totalDamage += log.dayDamage;
  }

  return WeeklyMonster(
    weekStart: weekStart,
    weekEnd: weekEnd,
    totalWeekDamage: totalDamage,
  );
}
