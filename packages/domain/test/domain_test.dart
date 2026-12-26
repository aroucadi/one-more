import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('Milestone 1 Core Specification Tests', () {
    test(
      'Case 1: Goals 20/0, 20 push_std -> 60 XP, level 2, 2 stars, damage 100',
      () {
        final log = DayLog(
          date: CivilDate(2026, 3, 1),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        );

        expect(log.trained, isTrue);
        expect(log.repXP, equals(40)); // 20 * 2
        expect(log.goalXP, equals(40)); // 20 * 2 + 0 * 4
        expect(log.dayXP, equals(60)); // min(40, 80) + 20
        expect(
          calculateLevel(log.dayXP),
          equals(2),
        ); // isqrt(60 ~/ 50) + 1 = 1 + 1 = 2
        expect(
          log.stars,
          equals(2),
        ); // push 20>=20, pull 0>=0; distinct variants == 1

        final damage = WeeklyMonster.calculateDayDamage(
          pushReps: log.totalPushReps,
          pullReps: log.totalPullReps,
          goalPush: log.goalPush,
          goalPull: log.goalPull,
        );
        expect(damage, equals(100));
      },
    );

    test(
      'Case 2: Goals 20/0, 500 push_std -> daily cap at 2 * goalXP (80) + 20 = 100 XP',
      () {
        final log = DayLog(
          date: CivilDate(2026, 3, 1),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 500)],
          goalPush: 20,
          goalPull: 0,
        );

        expect(log.trained, isTrue);
        expect(log.repXP, equals(1000)); // 500 * 2
        expect(log.goalXP, equals(40)); // 20 * 2 + 0 * 4 = 40
        expect(log.dayXP, equals(100)); // min(1000, 2 * 40) + 20 = 80 + 20
      },
    );

    test('Case 3: Goals 20/0, 1 push_wall -> 1 XP + 20 = 21 XP', () {
      final log = DayLog(
        date: CivilDate(2026, 3, 1),
        sets: const [WorkoutSet(exerciseId: 'push_wall', count: 1)],
        goalPush: 20,
        goalPull: 0,
      );

      expect(log.trained, isTrue);
      expect(log.repXP, equals(1)); // 1 * 1
      expect(log.goalXP, equals(40));
      expect(log.dayXP, equals(21)); // min(1, 80) + 20
      expect(log.stars, equals(1)); // trained=true, goalPush not met (1 < 20)
    });

    test(
      'Case 4: Goals 50/20, 50 push_std + 20 pull_over -> 200 XP, damage 100',
      () {
        final log = DayLog(
          date: CivilDate(2026, 3, 1),
          sets: const [
            WorkoutSet(exerciseId: 'push_std', count: 50),
            WorkoutSet(exerciseId: 'pull_over', count: 20),
          ],
          goalPush: 50,
          goalPull: 20,
        );

        expect(log.trained, isTrue);
        expect(log.totalPushReps, equals(50));
        expect(log.totalPullReps, equals(20));
        expect(log.repXP, equals(50 * 2 + 20 * 4)); // 180
        expect(log.goalXP, equals(50 * 2 + 20 * 4)); // 180
        expect(log.dayXP, equals(200)); // min(180, 360) + 20
        expect(log.stars, equals(3)); // 2 stars met + 2 distinct variants

        final damage = WeeklyMonster.calculateDayDamage(
          pushReps: log.totalPushReps,
          pullReps: log.totalPullReps,
          goalPush: log.goalPush,
          goalPull: log.goalPull,
        );
        expect(damage, equals(100));
      },
    );

    test(
      'Case 5: Train Mar 1-2, view Mar 4 (Mar 3 missed) -> chain 2, flame DIMMED',
      () {
        final logs = {
          CivilDate(2026, 3, 1): DayLog(
            date: CivilDate(2026, 3, 1),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
            goalPush: 20,
            goalPull: 0,
          ),
          CivilDate(2026, 3, 2): DayLog(
            date: CivilDate(2026, 3, 2),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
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
      },
    );

    test(
      'Case 6: Train Mar 1-2, view Mar 5 (Mar 3 & 4 missed) -> chain 0, flame UNLIT',
      () {
        final logs = {
          CivilDate(2026, 3, 1): DayLog(
            date: CivilDate(2026, 3, 1),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
            goalPush: 20,
            goalPull: 0,
          ),
          CivilDate(2026, 3, 2): DayLog(
            date: CivilDate(2026, 3, 2),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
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
      },
    );

    test(
      'Case 7: Train Mar 1, miss Mar 2, rest Mar 3, miss Mar 4, view Mar 5 -> chain 0',
      () {
        final logs = {
          CivilDate(2026, 3, 1): DayLog(
            date: CivilDate(2026, 3, 1),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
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
      },
    );

    test(
      'Case 8: Goals met 4 days in one week -> monster defeated (>= 400)',
      () {
        final monday = CivilDate(2026, 3, 2); // Monday
        final logs = <CivilDate, DayLog>{
          for (var i = 0; i < 4; i++)
            monday.addDays(i): DayLog(
              date: monday.addDays(i),
              sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
              goalPush: 20,
              goalPull: 0,
            ),
        };
        final weekDamage = WeeklyMonster.calculateWeekDamage(
          monday: monday,
          logs: logs,
        );
        expect(weekDamage, equals(400));
        expect(
          WeeklyMonster.isDefeated(totalWeekDamage: weekDamage),
          isTrue,
        );
        expect(isDefeated(totalWeekDamage: weekDamage), isTrue);
      },
    );

    test('Case 9: Future-dated day has no effect on streak calculation', () {
      final logs = {
        CivilDate(2026, 3, 1): DayLog(
          date: CivilDate(2026, 3, 1),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
        CivilDate(2026, 3, 10): DayLog(
          date: CivilDate(2026, 3, 10),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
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

  group('CivilDate Gregorian, ISO-8601 & Ordering Invariants', () {
    test('validates year range 1970..9999 and Gregorian month/day limits', () {
      expect(() => CivilDate(1969, 12, 31), throwsArgumentError);
      expect(() => CivilDate(10000, 1, 1), throwsArgumentError);
      expect(() => CivilDate(2026, 0, 1), throwsArgumentError);
      expect(() => CivilDate(2026, 13, 1), throwsArgumentError);
      expect(() => CivilDate(2026, 2, 29), throwsArgumentError);
      expect(() => CivilDate(2026, 2, 31), throwsArgumentError);
      expect(() => CivilDate(2026, 4, 31), throwsArgumentError);
      expect(() => CivilDate(2026, 6, 31), throwsArgumentError);
      expect(() => CivilDate(2026, 9, 31), throwsArgumentError);
      expect(() => CivilDate(2026, 11, 31), throwsArgumentError);
      expect(() => CivilDate(2026, 3, 0), throwsArgumentError);
      expect(() => CivilDate(2026, 3, 32), throwsArgumentError);
      expect(() => CivilDate(2100, 2, 29), throwsArgumentError);

      expect(CivilDate(2024, 2, 29).toString(), equals('2024-02-29'));
      expect(CivilDate(2000, 2, 29).toString(), equals('2000-02-29'));
      expect(CivilDate(1970, 1, 1).dayIndex, equals(0));
      expect(CivilDate(9999, 12, 31).toString(), equals('9999-12-31'));
    });

    test('CivilDate.parse strictly accepts YYYY-MM-DD and roundtrips', () {
      final dates = [
        CivilDate(1970, 1, 1),
        CivilDate(2000, 2, 29),
        CivilDate(2024, 2, 29),
        CivilDate(2026, 3, 1),
        CivilDate(9999, 12, 31),
      ];
      for (final d in dates) {
        final iso = d.toString();
        final parsed = CivilDate.parse(iso);
        expect(parsed, equals(d));
        expect(parsed.hashCode, equals(d.hashCode));
        expect(parsed.dayIndex, equals(d.dayIndex));
      }

      expect(() => CivilDate.parse('2026-3-1'), throwsArgumentError);
      expect(() => CivilDate.parse('2026/03/01'), throwsArgumentError);
      expect(() => CivilDate.parse('2026-02-29'), throwsArgumentError);
      expect(() => CivilDate.parse('2026-04-31'), throwsArgumentError);
      expect(() => CivilDate.parse('1969-12-31'), throwsArgumentError);
      expect(
        () => CivilDate.parse('2026-03-01T00:00:00Z'),
        throwsArgumentError,
      );
      expect(() => CivilDate.parse(' 2026-03-01 '), throwsArgumentError);
      expect(() => CivilDate.parse('not-a-date'), throwsArgumentError);
    });

    test('compareTo, isAfter, and isBefore are strictly isomorphic to dayIndex',
        () {
      final dates = [
        CivilDate(1970, 1, 1),
        CivilDate(1970, 1, 2),
        CivilDate(2000, 2, 29),
        CivilDate(2024, 2, 29),
        CivilDate(2026, 3, 1),
        CivilDate(2026, 3, 2),
        CivilDate(9999, 12, 31),
      ];
      for (final a in dates) {
        for (final b in dates) {
          expect(
            a.compareTo(b).sign,
            equals(a.dayIndex.compareTo(b.dayIndex).sign),
          );
          expect(a.isAfter(b), equals(a.dayIndex > b.dayIndex));
          expect(a.isBefore(b), equals(a.dayIndex < b.dayIndex));
        }
      }
    });

    test('addDays, daysBetween DST-safety, bounds guard, and weekday', () {
      final d = CivilDate(2026, 2, 28);
      final nextDay = d.addDays(1);
      expect(nextDay, equals(CivilDate(2026, 3, 1)));
      expect(d.daysBetween(nextDay), equals(1));
      expect(nextDay.daysBetween(d), equals(-1));

      // DST spring-forward date in North America (2026-03-08)
      final dstStart = CivilDate(2026, 3, 8);
      final dstNext = dstStart.addDays(1);
      expect(dstNext, equals(CivilDate(2026, 3, 9)));
      expect(dstStart.daysBetween(dstNext), equals(1));

      expect(CivilDate(2026, 3, 1).weekday, equals(DateTime.sunday));
      expect(CivilDate(2026, 3, 2).weekday, equals(DateTime.monday));

      expect(() => CivilDate(1970, 1, 1).addDays(-1), throwsArgumentError);
      expect(() => CivilDate(9999, 12, 31).addDays(1), throwsArgumentError);
    });
  });

  group('Exercise Catalogue & Isometric Hold Conversions', () {
    test('contains all Spec §6 variants (12 push, 16 pull) with exact weights',
        () {
      expect(exerciseCatalogue.length, equals(28));

      const expectedPush = <String, int>{
        'push_wall': 1,
        'push_knee': 1,
        'push_incline': 1,
        'push_std': 2,
        'push_wide': 2,
        'push_close': 2,
        'push_diamond': 3,
        'push_decline': 3,
        'push_pike': 3,
        'push_clap': 3,
        'push_archer': 4,
        'push_one_arm': 5,
      };

      const expectedPull = <String, int>{
        'pull_hang': 1,
        'pull_towel_hang': 2,
        'pull_row': 2,
        'pull_band': 2,
        'pull_negative': 3,
        'pull_over': 4,
        'pull_under': 4,
        'pull_neutral': 4,
        'pull_close': 4,
        'pull_wide': 5,
        'pull_commando': 5,
        'pull_towel': 5,
        'pull_chest': 6,
        'pull_lsit': 6,
        'pull_archer': 7,
        'pull_muscle_up': 8,
      };

      expect(expectedPush.length, equals(12));
      expect(expectedPull.length, equals(16));

      for (final entry in expectedPush.entries) {
        final variant = exerciseCatalogue[entry.key];
        expect(variant, isNotNull, reason: 'Missing push variant ${entry.key}');
        expect(variant!.id, equals(entry.key));
        expect(variant.category, equals(ExerciseCategory.push));
        expect(variant.weight, equals(entry.value));
        expect(variant.isIsometric, isFalse);
      }

      for (final entry in expectedPull.entries) {
        final variant = exerciseCatalogue[entry.key];
        expect(variant, isNotNull, reason: 'Missing pull variant ${entry.key}');
        expect(variant!.id, equals(entry.key));
        expect(variant.category, equals(ExerciseCategory.pull));
        expect(variant.weight, equals(entry.value));
      }
    });

    test('isometric variants enforce Two-Minute Rule and 10,000 rep ceiling',
        () {
      final deadHang = exerciseCatalogue['pull_hang']!;
      expect(deadHang.isIsometric, isTrue);
      expect(deadHang.secondsPerRep, equals(3));
      expect(deadHang.repsFromHoldSeconds(-10), equals(0));
      expect(deadHang.repsFromHoldSeconds(0), equals(0));
      expect(deadHang.repsFromHoldSeconds(1), equals(1)); // Two-Minute Rule
      expect(deadHang.repsFromHoldSeconds(2), equals(1));
      expect(deadHang.repsFromHoldSeconds(3), equals(1));
      expect(deadHang.repsFromHoldSeconds(5), equals(1));
      expect(deadHang.repsFromHoldSeconds(6), equals(2));
      expect(deadHang.repsFromHoldSeconds(30), equals(10));
      expect(deadHang.repsFromHoldSeconds(999999), equals(10000));

      final towelHang = exerciseCatalogue['pull_towel_hang']!;
      expect(towelHang.isIsometric, isTrue);
      expect(towelHang.secondsPerRep, equals(2));
      expect(towelHang.repsFromHoldSeconds(-1), equals(0));
      expect(towelHang.repsFromHoldSeconds(0), equals(0));
      expect(towelHang.repsFromHoldSeconds(1), equals(1)); // Two-Minute Rule
      expect(towelHang.repsFromHoldSeconds(2), equals(1));
      expect(towelHang.repsFromHoldSeconds(3), equals(1));
      expect(towelHang.repsFromHoldSeconds(4), equals(2));
      expect(towelHang.repsFromHoldSeconds(40), equals(20));
      expect(towelHang.repsFromHoldSeconds(999999), equals(10000));

      final nonIso = exerciseCatalogue['push_std']!;
      expect(nonIso.isIsometric, isFalse);
      expect(nonIso.secondsPerRep, isNull);
      expect(() => nonIso.repsFromHoldSeconds(10), throwsStateError);
    });
  });

  group('Pure-Integer isqrt Leveling, Saturating repXP & Immutability', () {
    test('isqrt computes exact floor integer square root', () {
      expect(isqrt(-50), equals(0));
      expect(isqrt(0), equals(0));
      expect(isqrt(1), equals(1));
      expect(isqrt(2), equals(1));
      expect(isqrt(3), equals(1));
      expect(isqrt(4), equals(2));
      expect(isqrt(8), equals(2));
      expect(isqrt(9), equals(3));
      expect(isqrt(15), equals(3));
      expect(isqrt(16), equals(4));
      expect(isqrt(999999), equals(999));
      expect(isqrt(1000000), equals(1000));
      expect(isqrt(900000000000000 - 1), equals(29999999));
      expect(isqrt(900000000000000), equals(30000000));
    });

    test('calculateLevel boundary XP values at 50*L^2 - 1 and 50*L^2', () {
      expect(calculateLevel(-500), equals(1));
      expect(calculateLevel(0), equals(1));
      expect(calculateLevel(49), equals(1));
      expect(calculateLevel(50), equals(2));
      for (var l = 1; l <= 50; l++) {
        final threshold = 50 * l * l;
        expect(
          calculateLevel(threshold - 1),
          equals(l),
          reason: 'Below threshold for L=${l + 1}',
        );
        expect(
          calculateLevel(threshold),
          equals(l + 1),
          reason: 'Exact threshold for L=${l + 1}',
        );
      }
    });

    test('saturating repXP is a commutative monoid bounded by maxDailyRepXP',
        () {
      expect(DayLog.maxDailyRepXP, equals(130000));
      expect(maxDailyRepXP, equals(130000));

      const setA = WorkoutSet(exerciseId: 'push_one_arm', count: 10000); // 50k
      const setB =
          WorkoutSet(exerciseId: 'pull_muscle_up', count: 10000); // 80k
      const setC = WorkoutSet(exerciseId: 'push_diamond', count: 5000); // 15k
      const setD = WorkoutSet(exerciseId: 'pull_over', count: 2500); // 10k

      // Permutations saturating at 130,000
      final saturatedPermutations = [
        [setA, setB, setC, setD],
        [setD, setC, setB, setA],
        [setC, setA, setD, setB],
        [setB, setD, setA, setC],
      ];
      for (final perm in saturatedPermutations) {
        final log = DayLog(
          date: CivilDate(2026, 3, 1),
          sets: perm,
          goalPush: 10000,
          goalPull: 10000,
        );
        expect(log.repXP, equals(130000));
      }

      // Permutations below saturation (50k + 15k + 10k = 75k)
      final unsaturatedPermutations = [
        [setA, setC, setD],
        [setA, setD, setC],
        [setC, setA, setD],
        [setC, setD, setA],
        [setD, setA, setC],
        [setD, setC, setA],
      ];
      for (final perm in unsaturatedPermutations) {
        final log = DayLog(
          date: CivilDate(2026, 3, 1),
          sets: perm,
          goalPush: 10000,
          goalPull: 10000,
        );
        expect(log.repXP, equals(75000));
      }
    });

    test('DayLog.sets is immutable and defensively copied', () {
      final mutableSets = <WorkoutSet>[
        const WorkoutSet(exerciseId: 'push_std', count: 10),
      ];
      final log = DayLog(
        date: CivilDate(2026, 3, 1),
        sets: mutableSets,
        goalPush: 20,
        goalPull: 0,
      );

      // Mutating caller's list does not affect DayLog
      mutableSets.add(const WorkoutSet(exerciseId: 'push_std', count: 100));
      expect(log.sets.length, equals(1));
      expect(log.totalPushReps, equals(10));

      // Mutating DayLog.sets directly throws UnsupportedError
      expect(
        () => log.sets.add(const WorkoutSet(exerciseId: 'push_wall', count: 1)),
        throwsUnsupportedError,
      );
      expect(() => log.sets.clear(), throwsUnsupportedError);
      expect(
        () => log.sets[0] = const WorkoutSet(exerciseId: 'push_wall', count: 1),
        throwsUnsupportedError,
      );
    });

    test('WorkoutSet and DayLog support value equality and hashCode', () {
      const s1 = WorkoutSet(exerciseId: 'push_std', count: 20);
      const s2 = WorkoutSet(exerciseId: 'push_std', count: 20);
      const s3 = WorkoutSet(exerciseId: 'push_std', count: 21);

      expect(s1, equals(s2));
      expect(s1.hashCode, equals(s2.hashCode));
      expect(s1, isNot(equals(s3)));

      final log1 = DayLog(
        date: CivilDate(2026, 3, 1),
        sets: [s1],
        goalPush: 20,
        goalPull: 10,
      );
      final log2 = DayLog(
        date: CivilDate(2026, 3, 1),
        sets: [s2],
        goalPush: 20,
        goalPull: 10,
      );
      final log3 = DayLog(
        date: CivilDate(2026, 3, 1),
        sets: [s3],
        goalPush: 20,
        goalPull: 10,
      );

      expect(log1, equals(log2));
      expect(log1.hashCode, equals(log2.hashCode));
      expect(log1, isNot(equals(log3)));
    });

    test('clamps goals and reps, prevents false stars/XP when untrained', () {
      expect(maxDailyGoalReps, equals(10000));
      expect(maxSetReps, equals(10000));

      final untrained = DayLog(
        date: CivilDate(2026, 3, 1),
        sets: const [
          WorkoutSet(exerciseId: 'push_std', count: 0),
          WorkoutSet(exerciseId: 'push_std', count: -5),
          WorkoutSet(exerciseId: 'unknown_id', count: 50),
        ],
        goalPush: -10,
        goalPull: 0,
      );

      expect(untrained.effectiveGoalPush, equals(1));
      expect(untrained.effectiveGoalPull, equals(0));
      expect(untrained.trained, isFalse);
      expect(untrained.stars, equals(0));
      expect(untrained.dayXP, equals(0));

      final trainedZeroPullGoal = DayLog(
        date: CivilDate(2026, 3, 1),
        sets: const [WorkoutSet(exerciseId: 'push_wall', count: 1)],
        goalPush: 0, // clamps to 1
        goalPull: -5, // clamps to 0
      );
      expect(trainedZeroPullGoal.trained, isTrue);
      expect(trainedZeroPullGoal.stars, equals(2));
      expect(trainedZeroPullGoal.goalXP, equals(2)); // 1 * 2 + 0 * 4
      expect(trainedZeroPullGoal.dayXP, equals(21)); // min(1, 4) + 20

      final extreme = DayLog(
        date: CivilDate(2026, 3, 1),
        sets: const [
          WorkoutSet(exerciseId: 'push_one_arm', count: 50000),
          WorkoutSet(exerciseId: 'push_std', count: 50000),
          WorkoutSet(exerciseId: 'pull_muscle_up', count: 50000),
        ],
        goalPush: 999999,
        goalPull: 999999,
      );
      expect(extreme.effectiveGoalPush, equals(10000));
      expect(extreme.effectiveGoalPull, equals(10000));
      expect(extreme.totalPushReps, equals(10000));
      expect(extreme.totalPullReps, equals(10000));
      expect(extreme.repXP, equals(DayLog.maxDailyRepXP));
      expect(extreme.goalXP, equals(10000 * 2 + 10000 * 4)); // 60,000
      expect(extreme.dayXP, equals(120000 + 20)); // min(130000, 120000) + 20
    });
  });

  group('WeeklyMonster Damage & §7.1 Future-Date Invariant', () {
    test(
      'zero/negative goals clamped to effectiveGP=1, effectiveGL=0 and partial truncation',
      () {
        expect(
          WeeklyMonster.calculateDayDamage(
            pushReps: 10,
            pullReps: 5,
            goalPush: 0,
            goalPull: -10,
          ),
          equals(100),
        );
        expect(
          calculateDayDamage(
            pushReps: 10,
            pullReps: 0,
            goalPush: 20,
            goalPull: 0,
          ),
          equals(50),
        );
        expect(
          WeeklyMonster.calculateDayDamage(
            pushReps: -50,
            pullReps: -50,
            goalPush: 20,
            goalPull: 10,
          ),
          equals(0),
        );
      },
    );

    test('eliminates 64-bit integer overflow on huge goals and reps', () {
      const maxInt = 0x7fffffffffffffff;
      final damage = WeeklyMonster.calculateDayDamage(
        pushReps: maxInt,
        pullReps: maxInt,
        goalPush: maxInt,
        goalPull: maxInt,
      );
      expect(damage, equals(100));
    });

    test(
      'calculateWeekDamage aggregates Monday..Sunday and ignores future-dated logs when asOfDate is set',
      () {
        final monday = CivilDate(2026, 3, 2); // Monday
        final logs = <CivilDate, DayLog>{
          monday: DayLog(
            date: monday, // Mon: 10/20 = 50
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
            goalPush: 20,
            goalPull: 0,
          ),
          monday.addDays(1): DayLog(
            date: monday.addDays(1), // Tue: 20/20 = 100
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
            goalPush: 20,
            goalPull: 0,
          ),
          monday.addDays(2): DayLog(
            date: monday.addDays(2), // Wed: 20/20 = 100
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
            goalPush: 20,
            goalPull: 0,
          ),
          monday.addDays(4): DayLog(
            date: monday.addDays(4), // Fri: 20/20 = 100
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
            goalPush: 20,
            goalPull: 0,
          ),
          monday.addDays(6): DayLog(
            date: monday.addDays(6), // Sun: 20/20 = 100
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
            goalPush: 20,
            goalPull: 0,
          ),
          // Out-of-window logs (prev Sunday and next Monday) must be ignored
          monday.addDays(-1): DayLog(
            date: monday.addDays(-1),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
            goalPush: 20,
            goalPull: 0,
          ),
          monday.addDays(7): DayLog(
            date: monday.addDays(7),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
            goalPush: 20,
            goalPull: 0,
          ),
        };

        // As of Wednesday (addDays(2)): Fri and Sun are future-dated -> 0 damage
        final asOfWed = WeeklyMonster.calculateWeekDamage(
          monday: monday,
          logs: logs,
          asOfDate: monday.addDays(2),
        );
        expect(asOfWed, equals(250)); // 50 + 100 + 100
        expect(WeeklyMonster.isDefeated(totalWeekDamage: asOfWed), isFalse);

        // As of Friday (addDays(4)): Sun is future-dated -> 0 damage
        final asOfFri = WeeklyMonster.calculateWeekDamage(
          monday: monday,
          logs: logs,
          asOfDate: monday.addDays(4),
        );
        expect(asOfFri, equals(350)); // 50 + 100 + 100 + 100
        expect(WeeklyMonster.isDefeated(totalWeekDamage: asOfFri), isFalse);

        // As of Sunday (addDays(6)) or null: full week counted -> 450 >= 400
        final asOfSun = WeeklyMonster.calculateWeekDamage(
          monday: monday,
          logs: logs,
          asOfDate: monday.addDays(6),
        );
        expect(asOfSun, equals(450));
        expect(WeeklyMonster.isDefeated(totalWeekDamage: asOfSun), isTrue);

        final noAsOf = WeeklyMonster.calculateWeekDamage(
          monday: monday,
          logs: logs,
        );
        expect(noAsOf, equals(450));
        expect(isDefeated(totalWeekDamage: noAsOf), isTrue);

        // As of date strictly before Monday -> all week logs are future-dated -> 0 damage
        final beforeWeek = WeeklyMonster.calculateWeekDamage(
          monday: monday,
          logs: logs,
          asOfDate: monday.addDays(-1),
        );
        expect(beforeWeek, equals(0));
      },
    );

    test('isDefeated checks totalWeekDamage >= WeeklyMonster.maxHp (400)', () {
      expect(WeeklyMonster.maxHp, equals(400));
      expect(WeeklyMonster.isDefeated(totalWeekDamage: 0), isFalse);
      expect(WeeklyMonster.isDefeated(totalWeekDamage: 399), isFalse);
      expect(WeeklyMonster.isDefeated(totalWeekDamage: 400), isTrue);
      expect(WeeklyMonster.isDefeated(totalWeekDamage: 700), isTrue);
      expect(isDefeated(totalWeekDamage: 399), isFalse);
      expect(isDefeated(totalWeekDamage: 400), isTrue);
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

  group('Streak Automaton & Multi-Day Planned Rest Intervals', () {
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
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
          goalPush: 10,
          goalPull: 0,
        ),
      };

      final state = evaluateStreak(
        logs: logs,
        plannedRestDays: {},
        asOfDate: CivilDate(2026, 3, 2),
      );

      expect(state.chain, equals(1));
      expect(state.miss, equals(0));
      expect(state.flame, equals(FlameState.lit));
    });

    test(
      'training on a planned rest day increments chain and keeps flame lit',
      () {
        final logs = {
          CivilDate(2026, 3, 1): DayLog(
            date: CivilDate(2026, 3, 1),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
            goalPush: 10,
            goalPull: 0,
          ),
          CivilDate(2026, 3, 2): DayLog(
            date: CivilDate(2026, 3, 2),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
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
      },
    );

    test(
      'recovering after 1 miss resets miss counter to 0 and relights flame',
      () {
        final logs = {
          CivilDate(2026, 3, 1): DayLog(
            date: CivilDate(2026, 3, 1),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
            goalPush: 10,
            goalPull: 0,
          ),
          CivilDate(2026, 3, 3): DayLog(
            date: CivilDate(2026, 3, 3),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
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
      },
    );

    test(
      '6 consecutive planned rest days across schedule shift preserves chain (daysBetween == 7)',
      () {
        // Train Thu Mar 5; schedule shifts so Fri-Sun (Mar 6-8) and Mon-Wed (Mar 9-11)
        // are 6 consecutive planned rest days; train again Thu Mar 12 (daysBetween == 7).
        final restDays = <CivilDate>{
          for (var d = 6; d <= 11; d++) CivilDate(2026, 3, d),
        };
        final logsBeforeMar12 = <CivilDate, DayLog>{
          CivilDate(2026, 3, 5): DayLog(
            date: CivilDate(2026, 3, 5),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
            goalPush: 20,
            goalPull: 0,
          ),
        };

        // Viewing Mar 12 before training: chain preserved and lit
        final beforeTraining = evaluateStreak(
          logs: logsBeforeMar12,
          plannedRestDays: restDays,
          asOfDate: CivilDate(2026, 3, 12),
        );
        expect(beforeTraining.chain, equals(1));
        expect(beforeTraining.miss, equals(0));
        expect(beforeTraining.flame, equals(FlameState.lit));

        // After training on Mar 12: chain increments to 2
        final logsWithMar12 = <CivilDate, DayLog>{
          ...logsBeforeMar12,
          CivilDate(2026, 3, 12): DayLog(
            date: CivilDate(2026, 3, 12),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
            goalPush: 20,
            goalPull: 0,
          ),
        };
        final afterTraining = evaluateStreak(
          logs: logsWithMar12,
          plannedRestDays: restDays,
          asOfDate: CivilDate(2026, 3, 12),
        );
        expect(afterTraining.chain, equals(2));
        expect(afterTraining.miss, equals(0));
        expect(afterTraining.flame, equals(FlameState.lit));

        // If Mar 12 is missed (daysBetween == 8 to Mar 13), flame dims instead of resetting
        final missedAfterRest = evaluateStreak(
          logs: logsBeforeMar12,
          plannedRestDays: restDays,
          asOfDate: CivilDate(2026, 3, 13),
        );
        expect(missedAfterRest.chain, equals(1));
        expect(missedAfterRest.miss, equals(1));
        expect(missedAfterRest.flame, equals(FlameState.dimmed));
      },
    );

    test(
      'handles boundary date 9999-12-31 safely without DateTime overflow',
      () {
        final logs = {
          CivilDate(9999, 12, 30): DayLog(
            date: CivilDate(9999, 12, 30),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
            goalPush: 10,
            goalPull: 0,
          ),
        };

        final state = evaluateStreak(
          logs: logs,
          plannedRestDays: {},
          asOfDate: CivilDate(9999, 12, 31),
        );

        expect(state.chain, equals(1));
        expect(state.miss, equals(0));
        expect(state.flame, equals(FlameState.lit));
      },
    );
  });
}
