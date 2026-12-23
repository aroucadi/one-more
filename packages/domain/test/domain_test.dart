import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('Milestone 1 Pure Dart Domain Core Specification Tests', () {
    // 1. Goals 20/0, 20 push_std: Expects exactly 60 XP, level 2, 2 stars, damage 100.
    test(
      'Case 1: Goals 20/0, 20 push_std -> 60 XP, level 2, 2 stars, damage 100',
      () {
        const date = CivilDate(2026, 3, 1);
        final log = DayLog(
          date: date,
          goalPush: 20,
          goalPull: 0,
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
        );

        expect(log.trained, isTrue);
        expect(log.totalPushReps, equals(20));
        expect(log.totalPullReps, equals(0));
        expect(log.repXP, equals(40));
        expect(log.goalXP, equals(40));
        expect(log.dayXP, equals(60));
        expect(calculateLevel(log.dayXP), equals(2));
        expect(rankForLevel(2), equals(Rank.spark));
        expect(log.stars, equals(2));
        expect(log.dayDamage, equals(100));
      },
    );

    // 2. Goals 20/0, 500 push_std: Expects daily cap at 2 * goalXP (80) + 20 = exactly 100 XP.
    test(
      'Case 2: Goals 20/0, 500 push_std -> Daily cap 2 * goalXP (80) + 20 = 100 XP',
      () {
        final log = DayLog(
          date: const CivilDate(2026, 3, 1),
          goalPush: 20,
          goalPull: 0,
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 500)],
        );

        expect(log.repXP, equals(1000));
        expect(log.goalXP, equals(40));
        expect(log.dayXP, equals(100));
      },
    );

    // 3. Goals 20/0, 1 push_wall: Expects 1 XP + 20 = exactly 21 XP.
    test('Case 3: Goals 20/0, 1 push_wall -> 1 XP + 20 bonus = 21 XP', () {
      final log = DayLog(
        date: const CivilDate(2026, 3, 1),
        goalPush: 20,
        goalPull: 0,
        sets: const [WorkoutSet(exerciseId: 'push_wall', count: 1)],
      );

      expect(log.repXP, equals(1));
      expect(log.goalXP, equals(40));
      expect(log.dayXP, equals(21));
      expect(log.stars, equals(1));
    });

    // 4. Goals 50/20, 50 push_std + 20 pull_over: Expects exactly 200 XP, damage 100.
    test(
      'Case 4: Goals 50/20, 50 push_std + 20 pull_over -> 200 XP, damage 100',
      () {
        final log = DayLog(
          date: const CivilDate(2026, 3, 1),
          goalPush: 50,
          goalPull: 20,
          sets: const [
            WorkoutSet(exerciseId: 'push_std', count: 50),
            WorkoutSet(exerciseId: 'pull_over', count: 20),
          ],
        );

        expect(log.repXP, equals(180));
        expect(log.goalXP, equals(180));
        expect(log.dayXP, equals(200));
        expect(log.stars, equals(3));
        expect(log.dayDamage, equals(100));
      },
    );

    // 5. Train Mar 1-2, view Mar 4 (Mar 3 missed): Expects chain 2, flame DIMMED.
    test(
      'Case 5: Train Mar 1-2, view Mar 4 (Mar 3 missed) -> chain 2, flame DIMMED',
      () {
        const mar1 = CivilDate(2026, 3, 1);
        const mar2 = CivilDate(2026, 3, 2);
        const mar4 = CivilDate(2026, 3, 4);

        final logs = {
          mar1: DayLog(
            date: mar1,
            goalPush: 20,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          ),
          mar2: DayLog(
            date: mar2,
            goalPush: 20,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          ),
        };

        final streak = evaluateStreak(
          logs: logs,
          plannedRestDays: const {},
          asOfDate: mar4,
        );

        expect(streak.chain, equals(2));
        expect(streak.miss, equals(1));
        expect(streak.flame, equals(FlameState.dimmed));
      },
    );

    // 6. Train Mar 1-2, view Mar 5 (Mar 3 & 4 missed): Expects chain 0, flame UNLIT.
    test(
      'Case 6: Train Mar 1-2, view Mar 5 (Mar 3 & 4 missed) -> chain 0, flame UNLIT',
      () {
        const mar1 = CivilDate(2026, 3, 1);
        const mar2 = CivilDate(2026, 3, 2);
        const mar5 = CivilDate(2026, 3, 5);

        final logs = {
          mar1: DayLog(
            date: mar1,
            goalPush: 20,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          ),
          mar2: DayLog(
            date: mar2,
            goalPush: 20,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          ),
        };

        final streak = evaluateStreak(
          logs: logs,
          plannedRestDays: const {},
          asOfDate: mar5,
        );

        expect(streak.chain, equals(0));
        expect(streak.miss, equals(0));
        expect(streak.flame, equals(FlameState.unlit));
      },
    );

    // 7. Train Mar 1, miss Mar 2, rest Mar 3, miss Mar 4, view Mar 5: Expects chain 0.
    test(
      'Case 7: Train Mar 1, miss Mar 2, rest Mar 3, miss Mar 4, view Mar 5 -> chain 0',
      () {
        const mar1 = CivilDate(2026, 3, 1);
        const mar3 = CivilDate(2026, 3, 3);
        const mar5 = CivilDate(2026, 3, 5);

        final logs = {
          mar1: DayLog(
            date: mar1,
            goalPush: 20,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          ),
        };

        final streak = evaluateStreak(
          logs: logs,
          plannedRestDays: {mar3},
          asOfDate: mar5,
        );

        expect(streak.chain, equals(0));
        expect(streak.miss, equals(0));
        expect(streak.flame, equals(FlameState.unlit));
      },
    );

    // 8. Goals met 4 days in one week: Expects monster defeated (totalWeekDamage >= 400).
    test(
      'Case 8: Goals met 4 days in one week -> monster defeated (totalWeekDamage >= 400)',
      () {
        const mon = CivilDate(2026, 3, 2);
        const tue = CivilDate(2026, 3, 3);
        const wed = CivilDate(2026, 3, 4);
        const thu = CivilDate(2026, 3, 5);
        const sun = CivilDate(2026, 3, 8);

        final logs = {
          mon: DayLog(
            date: mon,
            goalPush: 20,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          ),
          tue: DayLog(
            date: tue,
            goalPush: 20,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          ),
          wed: DayLog(
            date: wed,
            goalPush: 20,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          ),
          thu: DayLog(
            date: thu,
            goalPush: 20,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          ),
        };

        final monster = evaluateWeeklyMonster(logs: logs, asOfDate: sun);

        expect(monster.totalWeekDamage, equals(400));
        expect(monster.isDefeated, isTrue);
        expect(monster.remainingHp, equals(0));
      },
    );

    // 9. Future-dated day: Expects no effect on streak or monster calculation.
    test(
      'Case 9: Future-dated day -> no effect on streak, monster, or progression calculation',
      () {
        const mon = CivilDate(2026, 3, 2);
        const tue = CivilDate(2026, 3, 3);
        const wed = CivilDate(2026, 3, 4);
        const futureSameWeekThu = CivilDate(2026, 3, 5);
        const futureNextWeek = CivilDate(2026, 3, 10);

        final logs = {
          mon: DayLog(
            date: mon,
            goalPush: 20,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          ),
          tue: DayLog(
            date: tue,
            goalPush: 20,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          ),
          wed: DayLog(
            date: wed,
            goalPush: 20,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          ),
          futureSameWeekThu: DayLog(
            date: futureSameWeekThu,
            goalPush: 20,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          ),
          futureNextWeek: DayLog(
            date: futureNextWeek,
            goalPush: 20,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 50)],
          ),
        };

        // Evaluated as of Wednesday Mar 4: Thu Mar 5 and Tue Mar 10 must be ignored!
        final streak = evaluateStreak(
          logs: logs,
          plannedRestDays: const {},
          asOfDate: wed,
        );
        expect(streak.chain, equals(3));
        expect(streak.miss, equals(0));
        expect(streak.flame, equals(FlameState.lit));

        final monster = evaluateWeeklyMonster(logs: logs, asOfDate: wed);
        expect(monster.totalWeekDamage, equals(300));
        expect(monster.isDefeated, isFalse);

        final progression = evaluateProgression(logs: logs, asOfDate: wed);
        expect(progression.trainedDays, equals(3));
        expect(progression.totalXP, equals(180));
      },
    );
  });

  group('Catalogue & Additional Edge Cases', () {
    test('Exercise catalogue has all 28 variants with correct weights', () {
      expect(exerciseCatalogue.length, equals(28));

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
      expect(exerciseCatalogue['pull_towel']?.weight, equals(5));
      expect(exerciseCatalogue['pull_chest']?.weight, equals(6));
      expect(exerciseCatalogue['pull_lsit']?.weight, equals(6));
      expect(exerciseCatalogue['pull_archer']?.weight, equals(7));
      expect(exerciseCatalogue['pull_muscle_up']?.weight, equals(8));

      for (final id in exerciseCatalogue.keys) {
        final ex = exerciseCatalogue[id]!;
        if (id.startsWith('push_')) {
          expect(ex.category, equals(ExerciseCategory.push));
        } else {
          expect(ex.category, equals(ExerciseCategory.pull));
        }
      }
    });

    test('Level integer square-root boundaries and Rank thresholds', () {
      expect(calculateLevel(0), equals(1));
      expect(calculateLevel(49), equals(1));
      expect(calculateLevel(50), equals(2));
      expect(calculateLevel(199), equals(2));
      expect(calculateLevel(200), equals(3));
      expect(calculateLevel(449), equals(3));
      expect(calculateLevel(450), equals(4));
      expect(calculateLevel(799), equals(4));
      expect(calculateLevel(800), equals(5));
      expect(calculateLevel(42049), equals(29));
      expect(calculateLevel(42050), equals(30));

      expect(rankForLevel(1), equals(Rank.spark));
      expect(rankForLevel(4), equals(Rank.spark));
      expect(rankForLevel(5), equals(Rank.ember));
      expect(rankForLevel(9), equals(Rank.ember));
      expect(rankForLevel(10), equals(Rank.flame));
      expect(rankForLevel(14), equals(Rank.flame));
      expect(rankForLevel(15), equals(Rank.blaze));
      expect(rankForLevel(19), equals(Rank.blaze));
      expect(rankForLevel(20), equals(Rank.comet));
      expect(rankForLevel(29), equals(Rank.comet));
      expect(rankForLevel(30), equals(Rank.star));
      expect(rankForLevel(100), equals(Rank.star));
    });

    test('Star evaluation handles untrained days, 0-rep sets, and variety', () {
      const date = CivilDate(2026, 3, 1);

      final untrained =
          DayLog(date: date, goalPush: 0, goalPull: 0, sets: const []);
      expect(untrained.trained, isFalse);
      expect(untrained.dayXP, equals(0));
      expect(untrained.stars, equals(0));

      final zeroSecondSet = DayLog(
        date: date,
        goalPush: 20,
        goalPull: 0,
        sets: const [
          WorkoutSet(exerciseId: 'push_std', count: 20),
          WorkoutSet(exerciseId: 'push_wide', count: 0),
        ],
      );
      expect(zeroSecondSet.stars, equals(2));

      final pushVariety = DayLog(
        date: date,
        goalPush: 20,
        goalPull: 0,
        sets: const [
          WorkoutSet(exerciseId: 'push_std', count: 10),
          WorkoutSet(exerciseId: 'push_diamond', count: 10),
        ],
      );
      expect(pushVariety.stars, equals(3));
    });

    test('CivilDate DST-safe UTC arithmetic, leap years, and comparisons', () {
      const d1 = CivilDate(2026, 2, 28);
      final d2 = d1.addDays(1);
      expect(d2, equals(const CivilDate(2026, 3, 1)));
      expect(d1.daysBetween(d2), equals(1));
      expect(d2.daysBetween(d1), equals(-1));
      expect(d1 < d2, isTrue);
      expect(d2 > d1, isTrue);
      expect(d1.toString(), equals('2026-02-28'));
      expect(d2.toString(), equals('2026-03-01'));
      expect(const CivilDate(2026, 3, 2).weekday, equals(1));
      expect(const CivilDate(2026, 3, 8).weekday, equals(7));

      // Leap year 2024
      const leapFeb28 = CivilDate(2024, 2, 28);
      expect(leapFeb28.addDays(1), equals(const CivilDate(2024, 2, 29)));
      expect(leapFeb28.addDays(2), equals(const CivilDate(2024, 3, 1)));

      // DST spring-forward date in March
      const dstDay = CivilDate(2026, 3, 8);
      expect(dstDay.addDays(1), equals(const CivilDate(2026, 3, 9)));
      expect(dstDay.daysBetween(const CivilDate(2026, 3, 9)), equals(1));
    });

    test('Streak Never Miss Twice recovery and planned rest days', () {
      expect(
        evaluateStreak(
          logs: const {},
          plannedRestDays: {const CivilDate(2026, 3, 1)},
          asOfDate: const CivilDate(2026, 3, 5),
        ),
        equals(const StreakState(chain: 0, miss: 0, flame: FlameState.unlit)),
      );

      const mar1 = CivilDate(2026, 3, 1);
      const mar2 = CivilDate(2026, 3, 2);
      const mar3 = CivilDate(2026, 3, 3);

      // Train Mar 1, miss Mar 2 (dimmed), train Mar 3 -> recovers to chain 2, LIT!
      final recovered = evaluateStreak(
        logs: {
          mar1: DayLog(
            date: mar1,
            goalPush: 10,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
          ),
          mar3: DayLog(
            date: mar3,
            goalPush: 10,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
          ),
        },
        plannedRestDays: const {},
        asOfDate: mar3,
      );
      expect(
        recovered,
        equals(const StreakState(chain: 2, miss: 0, flame: FlameState.lit)),
      );

      // Planned rest on Mar 2 preserves lit state without miss
      final restPreserved = evaluateStreak(
        logs: {
          mar1: DayLog(
            date: mar1,
            goalPush: 10,
            goalPull: 0,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
          ),
        },
        plannedRestDays: {mar2},
        asOfDate: mar3,
      );
      expect(
        restPreserved,
        equals(const StreakState(chain: 1, miss: 0, flame: FlameState.lit)),
      );
    });
  });
}
