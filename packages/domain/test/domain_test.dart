import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('Milestone 1 Core Specification Tests', () {
    test('Case 1: Goals 20/0, 20 push_std -> 60 XP, level 2, 2 stars, damage 100', () {
      final log = DayLog(
        date: CivilDate(2026, 3, 1),
        sets: [const WorkoutSet(exerciseId: 'push_std', count: 20)],
        goalPush: 20,
        goalPull: 0,
      );

      expect(log.trained, isTrue);
      expect(log.repXP, equals(40)); // 20 * 2
      expect(log.goalXP, equals(40)); // 20 * 2 + 0 * 4
      expect(log.dayXP, equals(60)); // min(40, 80) + 20
      expect(calculateLevel(log.dayXP), equals(2)); // floor(sqrt(60/50)) + 1 = 1 + 1 = 2
      expect(log.stars, equals(2)); // push 20>=20, pull 0>=0; but distinct variants == 1

      final damage = WeeklyMonster.calculateDayDamage(
        pushReps: log.totalPushReps,
        pullReps: log.totalPullReps,
        goalPush: log.goalPush,
        goalPull: log.goalPull,
      );
      expect(damage, equals(100));
    });

    test('Case 2: Goals 20/0, 500 push_std -> daily cap at 2 * goalXP (80) + 20 = 100 XP', () {
      final log = DayLog(
        date: CivilDate(2026, 3, 1),
        sets: [const WorkoutSet(exerciseId: 'push_std', count: 500)],
        goalPush: 20,
        goalPull: 0,
      );

      expect(log.trained, isTrue);
      expect(log.repXP, equals(1000)); // 500 * 2
      expect(log.goalXP, equals(40)); // 20 * 2 + 0 * 4 = 40
      // dayXP = min(1000, 2 * 40) + 20 = 80 + 20 = 100
      expect(log.dayXP, equals(100));
    });

    test('Case 3: Goals 20/0, 1 push_wall -> 1 XP + 20 = 21 XP', () {
      final log = DayLog(
        date: CivilDate(2026, 3, 1),
        sets: [const WorkoutSet(exerciseId: 'push_wall', count: 1)],
        goalPush: 20,
        goalPull: 0,
      );

      expect(log.trained, isTrue);
      expect(log.repXP, equals(1)); // 1 * 1
      expect(log.goalXP, equals(40));
      expect(log.dayXP, equals(21)); // min(1, 80) + 20
      expect(log.stars, equals(1)); // trained=true, but goalPush not met (1 < 20)
    });

    test('Case 4: Goals 50/20, 50 push_std + 20 pull_over -> 200 XP, damage 100', () {
      final log = DayLog(
        date: CivilDate(2026, 3, 1),
        sets: [
          const WorkoutSet(exerciseId: 'push_std', count: 50),
          const WorkoutSet(exerciseId: 'pull_over', count: 20),
        ],
        goalPush: 50,
        goalPull: 20,
      );

      expect(log.trained, isTrue);
      expect(log.totalPushReps, equals(50));
      expect(log.totalPullReps, equals(20));
      expect(log.repXP, equals(50 * 2 + 20 * 4)); // 100 + 80 = 180
      expect(log.goalXP, equals(50 * 2 + 20 * 4)); // 180
      // dayXP = min(180, 360) + 20 = 200
      expect(log.dayXP, equals(200));
      expect(log.stars, equals(3)); // 2 stars met + 2 distinct variants

      final damage = WeeklyMonster.calculateDayDamage(
        pushReps: log.totalPushReps,
        pullReps: log.totalPullReps,
        goalPush: log.goalPush,
        goalPull: log.goalPull,
      );
      expect(damage, equals(100));
    });

    test('Case 5: Train Mar 1-2, view Mar 4 (Mar 3 missed) -> chain 2, flame DIMMED', () {
      final logs = {
        CivilDate(2026, 3, 1): DayLog(
          date: CivilDate(2026, 3, 1),
          sets: [const WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
        CivilDate(2026, 3, 2): DayLog(
          date: CivilDate(2026, 3, 2),
          sets: [const WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
      };

      final state = evaluateStreak(
        logs: logs,
        plannedRestDays: {},
        asOfDate: CivilDate(2026, 3, 4),
      );

      expect(state.chain, equals(2));
      expect(state.miss, equals(1));
      expect(state.flame, equals(FlameState.dimmed));
    });

    test('Case 6: Train Mar 1-2, view Mar 5 (Mar 3 & 4 missed) -> chain 0, flame UNLIT', () {
      final logs = {
        CivilDate(2026, 3, 1): DayLog(
          date: CivilDate(2026, 3, 1),
          sets: [const WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
        CivilDate(2026, 3, 2): DayLog(
          date: CivilDate(2026, 3, 2),
          sets: [const WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
      };

      final state = evaluateStreak(
        logs: logs,
        plannedRestDays: {},
        asOfDate: CivilDate(2026, 3, 5),
      );

      expect(state.chain, equals(0));
      expect(state.miss, equals(0));
      expect(state.flame, equals(FlameState.unlit));
    });

    test('Case 7: Train Mar 1, miss Mar 2, rest Mar 3, miss Mar 4, view Mar 5 -> chain 0', () {
      final logs = {
        CivilDate(2026, 3, 1): DayLog(
          date: CivilDate(2026, 3, 1),
          sets: [const WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
      };

      final state = evaluateStreak(
        logs: logs,
        plannedRestDays: {CivilDate(2026, 3, 3)},
        asOfDate: CivilDate(2026, 3, 5),
      );

      expect(state.chain, equals(0));
      expect(state.miss, equals(0));
      expect(state.flame, equals(FlameState.unlit));
    });

    test('Case 8: Goals met 4 days in one week -> monster defeated (>= 400)', () {
      final dayDamages = [100, 100, 100, 100, 0, 0, 0];
      final totalDamage = dayDamages.reduce((a, b) => a + b);
      expect(totalDamage, equals(400));
      expect(WeeklyMonster.isWeekDefeated(dayDamages), isTrue);
    });

    test('Case 9: Future-dated day has no effect on streak calculation', () {
      final logs = {
        CivilDate(2026, 3, 1): DayLog(
          date: CivilDate(2026, 3, 1),
          sets: [const WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
        // Future log on Mar 10
        CivilDate(2026, 3, 10): DayLog(
          date: CivilDate(2026, 3, 10),
          sets: [const WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
      };

      final state = evaluateStreak(
        logs: logs,
        plannedRestDays: {},
        asOfDate: CivilDate(2026, 3, 1),
      );

      expect(state.chain, equals(1));
      expect(state.miss, equals(0));
      expect(state.flame, equals(FlameState.lit));
    });
  });

  group('Exercise Catalogue Completeness', () {
    test('contains all 23 specified variants with correct category and weight', () {
      expect(exerciseCatalogue.length, equals(23));

      // Push variants: 12
      expect(exerciseCatalogue['push_wall']?.weight, equals(1));
      expect(exerciseCatalogue['push_knee']?.weight, equals(1));
      expect(exerciseCatalogue['push_incline']?.weight, equals(1));
      expect(exerciseCatalogue['push_std']?.weight, equals(2));
      expect(exerciseCatalogue['push_wide']?.weight, equals(2));
      expect(exerciseCatalogue['push_close']?.weight, equals(2));
      expect(exerciseCatalogue['push_diamond']?.weight, equals(3));
      expect(exerciseCatalogue['push_decline']?.weight, equals(3));
      expect(exerciseCatalogue['push_pike']?.weight, equals(3));
      expect(exerciseCatalogue['push_clap']?.weight, equals(3));
      expect(exerciseCatalogue['push_archer']?.weight, equals(4));
      expect(exerciseCatalogue['push_one_arm']?.weight, equals(5));

      // Pull variants: 11
      expect(exerciseCatalogue['pull_hang']?.weight, equals(1));
      expect(exerciseCatalogue['pull_towel_hang']?.weight, equals(2));
      expect(exerciseCatalogue['pull_row']?.weight, equals(2));
      expect(exerciseCatalogue['pull_band']?.weight, equals(2));
      expect(exerciseCatalogue['pull_negative']?.weight, equals(3));
      expect(exerciseCatalogue['pull_over']?.weight, equals(4));
      expect(exerciseCatalogue['pull_under']?.weight, equals(4));
      expect(exerciseCatalogue['pull_neutral']?.weight, equals(4));
      expect(exerciseCatalogue['pull_close']?.weight, equals(4));
      expect(exerciseCatalogue['pull_wide']?.weight, equals(5));
      expect(exerciseCatalogue['pull_commando']?.weight, equals(5));

      for (final ex in exerciseCatalogue.values) {
        if (ex.id.startsWith('push_')) {
          expect(ex.category, equals(ExerciseCategory.push));
        } else {
          expect(ex.category, equals(ExerciseCategory.pull));
        }
      }
    });
  });

  group('Rank Calculation Invariants', () {
    test('ranks correctly map across all level thresholds', () {
      expect(calculateRank(1), equals(Rank.spark));
      expect(calculateRank(4), equals(Rank.spark));
      expect(calculateRank(5), equals(Rank.ember));
      expect(calculateRank(9), equals(Rank.ember));
      expect(calculateRank(10), equals(Rank.flame));
      expect(calculateRank(14), equals(Rank.flame));
      expect(calculateRank(15), equals(Rank.blaze));
      expect(calculateRank(19), equals(Rank.blaze));
      expect(calculateRank(20), equals(Rank.comet));
      expect(calculateRank(29), equals(Rank.comet));
      expect(calculateRank(30), equals(Rank.star));
      expect(calculateRank(100), equals(Rank.star));
    });
  });

  group('CivilDate Calendar Invariants', () {
    test('value equality and string formatting', () {
      final d1 = CivilDate(2026, 3, 1);
      final d2 = CivilDate(2026, 3, 1);
      final d3 = CivilDate(2026, 3, 2);

      expect(d1, equals(d2));
      expect(d1.hashCode, equals(d2.hashCode));
      expect(d1 == d3, isFalse);
      expect(d1.toString(), equals('2026-03-01'));
      expect(d1.compareTo(d3), isNegative);
      expect(d3.compareTo(d1), isPositive);
    });

    test('addDays and daysBetween DST-safety', () {
      final d = CivilDate(2026, 2, 28);
      final nextDay = d.addDays(1);
      expect(nextDay, equals(CivilDate(2026, 3, 1)));
      expect(d.daysBetween(nextDay), equals(1));
      expect(nextDay.daysBetween(d), equals(-1));
    });

    test('weekday calculation (Monday = 1, Sunday = 7)', () {
      // 2026-03-01 is a Sunday (7)
      final d = CivilDate(2026, 3, 1);
      expect(d.weekday, equals(DateTime.sunday));
      // 2026-03-02 is Monday (1)
      expect(d.addDays(1).weekday, equals(DateTime.monday));
    });
  });

  group('Streak Edge Cases', () {
    test('no trained days returns chain 0, miss 0, unlit', () {
      final state = evaluateStreak(
        logs: {},
        plannedRestDays: {CivilDate(2026, 3, 1)},
        asOfDate: CivilDate(2026, 3, 5),
      );
      expect(state.chain, equals(0));
      expect(state.miss, equals(0));
      expect(state.flame, equals(FlameState.unlit));
    });

    test('today not yet trained preserves chain and lit status', () {
      final logs = {
        CivilDate(2026, 3, 1): DayLog(
          date: CivilDate(2026, 3, 1),
          sets: [const WorkoutSet(exerciseId: 'push_std', count: 10)],
          goalPush: 10,
          goalPull: 0,
        ),
      };

      // Viewing on Mar 2 (today) before training
      final state = evaluateStreak(
        logs: logs,
        plannedRestDays: {},
        asOfDate: CivilDate(2026, 3, 2),
      );

      expect(state.chain, equals(1));
      expect(state.miss, equals(0));
      expect(state.flame, equals(FlameState.lit));
    });

    test('training on a planned rest day still increments chain and keeps flame lit', () {
      final logs = {
        CivilDate(2026, 3, 1): DayLog(
          date: CivilDate(2026, 3, 1),
          sets: [const WorkoutSet(exerciseId: 'push_std', count: 10)],
          goalPush: 10,
          goalPull: 0,
        ),
        CivilDate(2026, 3, 2): DayLog(
          date: CivilDate(2026, 3, 2),
          sets: [const WorkoutSet(exerciseId: 'push_std', count: 10)],
          goalPush: 10,
          goalPull: 0,
        ),
      };

      final state = evaluateStreak(
        logs: logs,
        plannedRestDays: {CivilDate(2026, 3, 2)},
        asOfDate: CivilDate(2026, 3, 2),
      );

      expect(state.chain, equals(2));
      expect(state.miss, equals(0));
      expect(state.flame, equals(FlameState.lit));
    });

    test('recovering after 1 miss resets miss counter to 0 and relights flame', () {
      final logs = {
        CivilDate(2026, 3, 1): DayLog(
          date: CivilDate(2026, 3, 1),
          sets: [const WorkoutSet(exerciseId: 'push_std', count: 10)],
          goalPush: 10,
          goalPull: 0,
        ),
        // Mar 2 missed
        CivilDate(2026, 3, 3): DayLog(
          date: CivilDate(2026, 3, 3),
          sets: [const WorkoutSet(exerciseId: 'push_std', count: 10)],
          goalPush: 10,
          goalPull: 0,
        ),
      };

      final state = evaluateStreak(
        logs: logs,
        plannedRestDays: {},
        asOfDate: CivilDate(2026, 3, 3),
      );

      expect(state.chain, equals(2));
      expect(state.miss, equals(0));
      expect(state.flame, equals(FlameState.lit));
    });
  });

  group('Monster Damage Edge Cases', () {
    test('zero goals clamped to effectiveGP=1, effectiveGL=0', () {
      final damage = WeeklyMonster.calculateDayDamage(
        pushReps: 10,
        pullReps: 5,
        goalPush: 0,
        goalPull: 0,
      );
      // effectiveGP = max(1, 0) = 1, effectiveGL = max(0, 0) = 0, denom = 1
      // 100 * (min(10, 1) + min(5, 0)) / 1 = 100 * 1 / 1 = 100
      expect(damage, equals(100));
    });

    test('partial damage matches integer truncation formula', () {
      final damage = WeeklyMonster.calculateDayDamage(
        pushReps: 10,
        pullReps: 0,
        goalPush: 20,
        goalPull: 0,
      );
      // effectiveGP = 20, effectiveGL = 0, denom = 20
      // 100 * min(10, 20) / 20 = 1000 / 20 = 50
      expect(damage, equals(50));
    });
  });
}
