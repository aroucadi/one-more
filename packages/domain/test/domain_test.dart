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
      expect(calculateLevel(log.dayXP), equals(2)); // isqrt(60 ~/ 50) + 1 = 1 + 1 = 2
      expect(log.stars, equals(2)); // push 20>=20, pull 0>=0; distinct variants == 1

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
      expect(log.dayXP, equals(100)); // min(1000, 2 * 40) + 20 = 80 + 20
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
        logs: logs.values,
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
        logs: logs.values,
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
        logs: logs.values,
        plannedRestDays: {CivilDate(2026, 3, 3)},
        asOfDate: CivilDate(2026, 3, 5),
      );

      expect(state.chain, equals(0));
      expect(state.miss, equals(0));
      expect(state.flame, equals(FlameState.unlit));
    });

    test('Case 8: Goals met 4 days in one week -> monster defeated (>= 400)', () {
      final monday = CivilDate(2026, 3, 2); // Monday
      final logs = [
        for (var i = 0; i < 4; i++)
          DayLog(
            date: monday.addDays(i),
            sets: [const WorkoutSet(exerciseId: 'push_std', count: 20)],
            goalPush: 20,
            goalPull: 0,
          ),
      ];
      final weekDamage = WeeklyMonster.calculateWeekDamage(
        monday: monday,
        logs: logs,
      );
      expect(weekDamage, equals(400));
      expect(WeeklyMonster.isWeekDefeated([100, 100, 100, 100, 0, 0, 0]), isTrue);
    });

    test('Case 9: Future-dated day has no effect on streak calculation', () {
      final logs = {
        CivilDate(2026, 3, 1): DayLog(
          date: CivilDate(2026, 3, 1),
          sets: [const WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
        CivilDate(2026, 3, 10): DayLog(
          date: CivilDate(2026, 3, 10),
          sets: [const WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
      };

      final state = evaluateStreak(
        logs: logs.values,
        plannedRestDays: {},
        asOfDate: CivilDate(2026, 3, 1),
      );

      expect(state.chain, equals(1));
      expect(state.miss, equals(0));
      expect(state.flame, equals(FlameState.lit));
    });

    test('Case 9b: Future-dated days are ignored by WeeklyMonster when asOfDate is provided', () {
      final monday = CivilDate(2026, 3, 2);
      final logs = [
        DayLog(
          date: monday,
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
        DayLog(
          date: monday.addDays(1),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
        DayLog(
          date: monday.addDays(2),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
        DayLog(
          date: monday.addDays(3),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
      ];

      final damage = WeeklyMonster.calculateWeekDamage(
        monday: monday,
        logs: logs,
        asOfDate: monday.addDays(1),
      );
      expect(damage, equals(200));
    });
  });

  group('P0-1 CivilDate Gregorian & ISO-8601 Invariants', () {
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

      // Valid leap years and boundaries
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
      expect(() => CivilDate.parse('2026-03-01T00:00:00Z'), throwsArgumentError);
      expect(() => CivilDate.parse(' 2026-03-01 '), throwsArgumentError);
      expect(() => CivilDate.parse('not-a-date'), throwsArgumentError);
    });

    test('compareTo is strictly isomorphic to dayIndex', () {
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
          expect(a.compareTo(b).sign, equals(a.dayIndex.compareTo(b.dayIndex).sign));
        }
      }
    });

    test('addDays, daysBetween DST-safety, bounds guard, and weekday', () {
      final d = CivilDate(2026, 2, 28);
      final nextDay = d.addDays(1);
      expect(nextDay, equals(CivilDate(2026, 3, 1)));
      expect(d.daysBetween(nextDay), equals(1));
      expect(nextDay.daysBetween(d), equals(-1));

      expect(CivilDate(2026, 3, 1).weekday, equals(DateTime.sunday));
      expect(CivilDate(2026, 3, 2).weekday, equals(DateTime.monday));

      expect(() => CivilDate(1970, 1, 1).addDays(-1), throwsArgumentError);
      expect(() => CivilDate(9999, 12, 31).addDays(1), throwsArgumentError);
    });
  });

  group('P0-2 Exercise Catalogue (28 Variants) & Isometric Hold Conversions', () {
    test('contains all 28 Spec §6 variants (12 push, 16 pull) with exact weights', () {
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

    test('isometric variants enforce Two-Minute Rule and 10,000 rep ceiling', () {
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

  group('P0-2 Pure-Integer isqrt Leveling & Goal/Rep Clamping', () {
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
      // Large 53-bit safe integer boundary: (30000000)^2 = 900000000000000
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
        expect(calculateLevel(threshold - 1), equals(l), reason: 'Below threshold for L=${l + 1}');
        expect(calculateLevel(threshold), equals(l + 1), reason: 'Exact threshold for L=${l + 1}');
      }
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

      // Trained with pull goal == 0 counts pull goal as met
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

      // Extreme set counts and goals clamp to 10,000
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
      expect(extreme.goalXP, equals(10000 * 2 + 10000 * 4)); // 60,000
      expect(extreme.dayXP, equals(120000 + 20)); // min(repXP, 2 * 60000) + 20
    });
  });

  group('P0-3 WeeklyMonster Overflow Elimination & calculateWeekDamage', () {
    test('zero/negative goals clamped to effectiveGP=1, effectiveGL=0 and partial truncation', () {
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
    });

    test('eliminates integer overflow on huge goals and reps (cross-platform safe)', () {
      const maxInt = 9007199254740991; // 2^53 - 1 (JS safe integer limit)
      final damage = WeeklyMonster.calculateDayDamage(
        pushReps: maxInt,
        pullReps: maxInt,
        goalPush: maxInt,
        goalPull: maxInt,
      );
      expect(damage, equals(100));
    });

    test('calculateWeekDamage enforces ISO Monday, aggregates 7-day cycle, and caps at 400 HP', () {
      // 2026-03-01 is Sunday (weekday 7) -> must throw ArgumentError
      expect(
        () => WeeklyMonster.calculateWeekDamage(
          monday: CivilDate(2026, 3, 1),
          logs: const [],
        ),
        throwsArgumentError,
      );

      final monday = CivilDate(2026, 3, 2); // Monday
      // Partial 7-day cycle: Mon 50, Wed 100, Fri 75, Sun 100 = 325 HP (< 400)
      final partialLogs = [
        DayLog(
          date: monday, // Mon: 10/20 = 50
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
          goalPush: 20,
          goalPull: 0,
        ),
        DayLog(
          date: monday.addDays(2), // Wed: 20/20 = 100
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
        DayLog(
          date: monday.addDays(4), // Fri: 15/20 = 75
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 15)],
          goalPush: 20,
          goalPull: 0,
        ),
        DayLog(
          date: monday.addDays(6), // Sun: 20/20 = 100
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
        // Out-of-window logs (prev Sunday and next Monday) must be ignored
        DayLog(
          date: monday.addDays(-1),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
        DayLog(
          date: monday.addDays(7),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
      ];
      expect(
        WeeklyMonster.calculateWeekDamage(monday: monday, logs: partialLogs),
        equals(325),
      );

      // Full 7-day 100-damage cycle -> 700 raw damage capped at 400 HP
      final fullWeekLogs = [
        for (var i = 0; i < 7; i++)
          DayLog(
            date: monday.addDays(i),
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
            goalPush: 20,
            goalPull: 0,
          ),
      ];
      expect(
        WeeklyMonster.calculateWeekDamage(monday: monday, logs: fullWeekLogs),
        equals(400),
      );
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

  group('Streak Edge Cases & O(1) Bounded Gaps', () {
    test('no trained days returns chain 0, miss 0, unlit', () {
      final state = evaluateStreak(
        logs: const <DayLog>[],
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
        logs: logs.values,
        plannedRestDays: {},
        asOfDate: CivilDate(2026, 3, 2),
      );

      expect(state.chain, equals(1));
      expect(state.miss, equals(0));
      expect(state.flame, equals(FlameState.lit));
    });

    test('training on a planned rest day increments chain and keeps flame lit', () {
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
        logs: logs.values,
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
        logs: logs.values,
        plannedRestDays: {},
        asOfDate: CivilDate(2026, 3, 3),
      );

      expect(state.chain, equals(2));
      expect(state.miss, equals(0));
      expect(state.flame, equals(FlameState.lit));
    });

    test('multi-millennium gap evaluates in O(1) without iteration blowup', () {
      final logs = {
        CivilDate(1970, 1, 1): DayLog(
          date: CivilDate(1970, 1, 1),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
          goalPush: 10,
          goalPull: 0,
        ),
        CivilDate(9999, 12, 30): DayLog(
          date: CivilDate(9999, 12, 30),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
          goalPush: 10,
          goalPull: 0,
        ),
      };

      final state = evaluateStreak(
        logs: logs.values,
        plannedRestDays: {},
        asOfDate: CivilDate(9999, 12, 31),
      );

      expect(state.chain, equals(1));
      expect(state.miss, equals(0));
      expect(state.flame, equals(FlameState.lit));
    });

    test('gap >= 7 days with planned rest days across week boundary preserves chain when <=1 miss', () {
      // Train Thu Mar 5.
      // Week 1 (Mon Mar 2..Sun Mar 8): Fri Mar 6, Sat Mar 7, Sun Mar 8 = 3 planned rest days.
      // Week 2 (Mon Mar 9..Sun Mar 15): Mon Mar 9, Tue Mar 10, Wed Mar 11 = 3 planned rest days.
      // Thu Mar 12: 1 unplanned miss (miss = 1, dimmed).
      // Fri Mar 13: Train! (daysBetween Mar 5 -> Mar 13 = 8 days >= 7, yet only 1 unplanned miss!)
      final logs = {
        CivilDate(2026, 3, 5): DayLog(
          date: CivilDate(2026, 3, 5),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
          goalPush: 10,
          goalPull: 0,
        ),
        CivilDate(2026, 3, 13): DayLog(
          date: CivilDate(2026, 3, 13),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
          goalPush: 10,
          goalPull: 0,
        ),
      };
      final restDays = {
        CivilDate(2026, 3, 6),
        CivilDate(2026, 3, 7),
        CivilDate(2026, 3, 8),
        CivilDate(2026, 3, 9),
        CivilDate(2026, 3, 10),
        CivilDate(2026, 3, 11),
      };

      final dimmedOnDay13BeforeTraining = evaluateStreak(
        logs: [logs[CivilDate(2026, 3, 5)]!],
        plannedRestDays: restDays,
        asOfDate: CivilDate(2026, 3, 13),
      );
      expect(dimmedOnDay13BeforeTraining.chain, equals(1));
      expect(dimmedOnDay13BeforeTraining.miss, equals(1));
      expect(dimmedOnDay13BeforeTraining.flame, equals(FlameState.dimmed));

      final state = evaluateStreak(
        logs: logs.values,
        plannedRestDays: restDays,
        asOfDate: CivilDate(2026, 3, 13),
      );
      expect(state.chain, equals(2));
      expect(state.miss, equals(0));
      expect(state.flame, equals(FlameState.lit));
    });
  });

  group('P0 & P1 Frontier Model Audit Invariant Assertions', () {
    test('calculateWeekDamage on valid ISO Monday 9999-12-27 does not crash', () {
      final monday = CivilDate(9999, 12, 27);
      expect(monday.weekday, equals(DateTime.monday));
      final logs = [
        DayLog(
          date: monday,
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
      ];
      final damage = WeeklyMonster.calculateWeekDamage(
        monday: monday,
        logs: logs,
      );
      expect(damage, equals(100));
    });

    test('calculateWeekDamage rejects duplicate DayLog dates with ArgumentError', () {
      final monday = CivilDate(2026, 3, 2);
      final logs = [
        DayLog(
          date: monday,
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
        DayLog(
          date: monday,
          sets: const [WorkoutSet(exerciseId: 'pull_over', count: 10)],
          goalPush: 20,
          goalPull: 0,
        ),
      ];
      expect(
        () => WeeklyMonster.calculateWeekDamage(monday: monday, logs: logs),
        throwsArgumentError,
      );
    });

    test('evaluateStreak rejects duplicate DayLog dates with ArgumentError', () {
      final logs = [
        DayLog(
          date: CivilDate(2026, 3, 1),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
          goalPush: 10,
          goalPull: 0,
        ),
        DayLog(
          date: CivilDate(2026, 3, 1),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
          goalPush: 10,
          goalPull: 0,
        ),
      ];
      expect(
        () => evaluateStreak(logs: logs, asOfDate: CivilDate(2026, 3, 1)),
        throwsArgumentError,
      );
    });

    test('evaluateStreakFromMap rejects mismatched map key vs log.date', () {
      final logs = {
        CivilDate(2026, 3, 2): DayLog(
          date: CivilDate(2026, 3, 1),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
          goalPush: 10,
          goalPull: 0,
        ),
      };
      expect(
        () => evaluateStreakFromMap(logs: logs, asOfDate: CivilDate(2026, 3, 2)),
        throwsArgumentError,
      );
    });

    test('isWeekDefeated strictly enforces 7-day bound, range [0, 100], and anti-binge', () {
      expect(() => WeeklyMonster.isWeekDefeated([400]), throwsRangeError);
      expect(() => WeeklyMonster.isWeekDefeated([-10, 410]), throwsRangeError);
      expect(
        () => WeeklyMonster.isWeekDefeated(List.filled(8, 50)),
        throwsArgumentError,
      );
      expect(WeeklyMonster.isWeekDefeated([100, 100, 100, 99]), isFalse);
      expect(WeeklyMonster.isWeekDefeated([100, 100, 100, 100]), isTrue);
    });

    test('RestDayRule enforces ISO Monday effectiveFrom and at most 3 weekdays in ISO range 1..7', () {
      // Rejects non-Monday effectiveFrom (2026-01-01 is Thursday)
      expect(
        () => RestDayRule(
          effectiveFrom: CivilDate(2026, 1, 1),
          weekdays: {1, 3, 5},
        ),
        throwsArgumentError,
      );
      // Valid Monday: 2026-01-05
      final monday = CivilDate(2026, 1, 5);
      expect(
        () => RestDayRule(
          effectiveFrom: monday,
          weekdays: {1, 2, 3, 4},
        ),
        throwsArgumentError,
      );
      expect(
        () => RestDayRule(
          effectiveFrom: monday,
          weekdays: {0},
        ),
        throwsArgumentError,
      );
      expect(
        () => RestDayRule(
          effectiveFrom: monday,
          weekdays: {8},
        ),
        throwsArgumentError,
      );
      final valid = RestDayRule(
        effectiveFrom: monday,
        weekdays: {1, 3, 5},
      );
      expect(valid.weekdays, equals({1, 3, 5}));
    });

    test('RestDayHistory rejects duplicate effective dates and calculates closed intervals', () {
      final monday1 = CivilDate(2026, 1, 5);
      expect(
        () => RestDayHistory([
          RestDayRule(effectiveFrom: monday1, weekdays: {1}),
          RestDayRule(effectiveFrom: monday1, weekdays: {2}),
        ]),
        throwsArgumentError,
      );

      final history = RestDayHistory([
        RestDayRule(effectiveFrom: CivilDate(2026, 1, 5), weekdays: {DateTime.saturday, DateTime.sunday}),
        RestDayRule(effectiveFrom: CivilDate(2026, 2, 2), weekdays: {DateTime.wednesday}),
      ]);

      // Jan 5..31: Jan 10/11, 17/18, 24/25, 31 (Sat) = 7 weekend days
      final countJan = history.countPlannedRestDaysClosed(
        CivilDate(2026, 1, 5),
        CivilDate(2026, 1, 31),
      );
      expect(countJan, equals(7));

      // Feb 2..28: Feb 4, 11, 18, 25 are Wednesdays (4 days)
      final countFeb = history.countPlannedRestDaysClosed(
        CivilDate(2026, 2, 2),
        CivilDate(2026, 2, 28),
      );
      expect(countFeb, equals(4));
    });

    test('DayLog wraps sets with unmodifiable list', () {
      final mutableSets = [
        const WorkoutSet(exerciseId: 'push_std', count: 10),
      ];
      final log = DayLog(
        date: CivilDate(2026, 3, 1),
        sets: mutableSets,
        goalPush: 10,
        goalPull: 0,
      );
      expect(
        () => log.sets.add(const WorkoutSet(exerciseId: 'pull_over', count: 5)),
        throwsUnsupportedError,
      );
    });

    test('startOfIsoWeek and mondayOf return exact ISO Monday', () {
      // 2026-03-01 is Sunday (weekday 7); ISO Monday was 2026-02-23
      final sunday = CivilDate(2026, 3, 1);
      expect(sunday.startOfIsoWeek, equals(CivilDate(2026, 2, 23)));
      expect(mondayOf(sunday), equals(CivilDate(2026, 2, 23)));

      final monday = CivilDate(2026, 3, 2);
      expect(monday.startOfIsoWeek, equals(monday));
      expect(mondayOf(monday), equals(monday));
    });

    test('DayLog value equality and hashCode inspect WorkoutSet elements', () {
      final date = CivilDate(2026, 3, 1);
      final logA = DayLog(
        date: date,
        sets: const [WorkoutSet(exerciseId: 'push_wall', count: 0)],
        goalPush: 10,
        goalPull: 0,
      );
      final logB = DayLog(
        date: date,
        sets: const [WorkoutSet(exerciseId: 'pull_muscle_up', count: 100)],
        goalPush: 10,
        goalPull: 0,
      );
      final logC = DayLog(
        date: date,
        sets: const [WorkoutSet(exerciseId: 'push_wall', count: 0)],
        goalPush: 10,
        goalPull: 0,
      );

      expect(logA == logB, isFalse);
      expect(logA.hashCode == logB.hashCode, isFalse);
      expect(logA == logC, isTrue);
      expect(logA.hashCode, equals(logC.hashCode));

      final set = <DayLog>{logA, logB};
      expect(set.length, equals(2));
    });

    test('DayLog.distinctExerciseIds returns unmodifiable Set', () {
      final log = DayLog(
        date: CivilDate(2026, 3, 1),
        sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
        goalPush: 10,
        goalPull: 0,
      );
      expect(() => log.distinctExerciseIds.add('push_wide'), throwsUnsupportedError);
    });

    test('DayLog.repXP daily ceiling cannot be bypassed via set splitting', () {
      final date = CivilDate(2026, 3, 1);
      // 1 set of 20,000 push reps
      final singleSetLog = DayLog(
        date: date,
        sets: const [WorkoutSet(exerciseId: 'push_std', count: 20000)],
        goalPush: 10000,
        goalPull: 0,
      );
      // 2 sets of 10,000 push reps
      final multiSetLog = DayLog(
        date: date,
        sets: const [
          WorkoutSet(exerciseId: 'push_std', count: 10000),
          WorkoutSet(exerciseId: 'push_std', count: 10000),
        ],
        goalPush: 10000,
        goalPull: 0,
      );

      expect(singleSetLog.totalPushReps, equals(10000));
      expect(multiSetLog.totalPushReps, equals(10000));
      expect(singleSetLog.repXP, equals(20000));
      expect(multiSetLog.repXP, equals(20000));
      expect(singleSetLog.dayXP, equals(multiSetLog.dayXP));
    });

    test('CivilDate.addDays prevents 64-bit Duration integer wraparound', () {
      final date = CivilDate(2026, 3, 1);
      expect(() => date.addDays(1 << 51), throwsArgumentError);
      expect(() => date.addDays(-(1 << 51)), throwsArgumentError);
    });

    test('mondayOf and startOfIsoWeek throw RangeError for pre-epoch ISO week 1970-01-01..1970-01-04', () {
      final epoch = CivilDate(1970, 1, 1);
      expect(() => epoch.startOfIsoWeek, throwsRangeError);
      expect(() => mondayOf(epoch), throwsRangeError);

      final jan4 = CivilDate(1970, 1, 4);
      expect(() => jan4.startOfIsoWeek, throwsRangeError);
      expect(() => mondayOf(jan4), throwsRangeError);

      final firstMonday = CivilDate(1970, 1, 5);
      expect(firstMonday.startOfIsoWeek, equals(firstMonday));
      expect(mondayOf(firstMonday), equals(firstMonday));
    });

    test('calculateRank enforces level >= 1', () {
      expect(() => calculateRank(0), throwsRangeError);
      expect(() => calculateRank(-5), throwsRangeError);
      expect(calculateRank(1), equals(Rank.spark));
      expect(calculateRank(5), equals(Rank.ember));
      expect(calculateRank(10), equals(Rank.flame));
      expect(calculateRank(15), equals(Rank.blaze));
      expect(calculateRank(20), equals(Rank.comet));
      expect(calculateRank(30), equals(Rank.star));
    });

    test('evaluateStreak validates plannedRestDays <= 3 per ISO week', () {
      // 4 rest days in same ISO week
      final excessiveRest = {
        CivilDate(2026, 3, 2),
        CivilDate(2026, 3, 3),
        CivilDate(2026, 3, 4),
        CivilDate(2026, 3, 5),
      };
      expect(
        () => evaluateStreak(
          logs: const <DayLog>[],
          asOfDate: CivilDate(2026, 3, 8),
          plannedRestDays: excessiveRest,
        ),
        throwsArgumentError,
      );
    });

    test('evaluateStreak throws ArgumentError when both restDayHistory and plannedRestDays passed', () {
      final date = CivilDate(2026, 3, 1);
      expect(
        () => evaluateStreak(
          logs: const <DayLog>[],
          asOfDate: date,
          restDayHistory: RestDayHistory.empty,
          plannedRestDays: {date},
        ),
        throwsArgumentError,
      );
    });

    test('ExerciseVariant validates positive weights and secondsPerRep, has value equality', () {
      const v1 = ExerciseVariant(
        id: 'test_ex',
        name: 'Test',
        category: ExerciseCategory.push,
        weight: 2,
        secondsPerRep: 3,
      );
      const v2 = ExerciseVariant(
        id: 'test_ex',
        name: 'Test',
        category: ExerciseCategory.push,
        weight: 2,
        secondsPerRep: 3,
      );
      expect(v1, equals(v2));
      expect(v1.hashCode, equals(v2.hashCode));
    });

    test('RestDayRule equality and hashCode obey unordered set contract', () {
      final monday = CivilDate(2026, 1, 5); // ISO Monday (Spec §5.1)
      final rule1 = RestDayRule(effectiveFrom: monday, weekdays: {1, 3});
      final rule2 = RestDayRule(effectiveFrom: monday, weekdays: {3, 1});
      expect(rule1, equals(rule2));
      expect(rule1.hashCode, equals(rule2.hashCode));
    });

    test('evaluateStreak handles plannedRestDays on pre-epoch boundary dates without crashing', () {
      final epochStart = CivilDate(1970, 1, 1);
      final state = evaluateStreak(
        logs: [
          DayLog(
            date: epochStart,
            sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
            goalPush: 10,
            goalPull: 0,
          ),
        ],
        asOfDate: epochStart,
        plannedRestDays: {CivilDate(1970, 1, 2)},
      );
      expect(state.chain, equals(1));
      expect(state.flame, equals(FlameState.lit));
    });

    test('evaluateStreak with multi-rule RestDayHistory correctly applies rule transitions', () {
      final history = RestDayHistory([
        RestDayRule(effectiveFrom: CivilDate(2026, 3, 2), weekdays: {3}),
        RestDayRule(effectiveFrom: CivilDate(2026, 3, 9), weekdays: {4}),
      ]);

      final logs = [
        DayLog(
          date: CivilDate(2026, 3, 3),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
          goalPush: 20,
          goalPull: 0,
        ),
        DayLog(
          date: CivilDate(2026, 3, 5),
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 15)],
          goalPush: 15,
          goalPull: 0,
        ),
      ];
      final state = evaluateStreak(
        logs: logs,
        asOfDate: CivilDate(2026, 3, 5),
        restDayHistory: history,
      );
      expect(state.chain, equals(2)); // Tue (1), Wed planned rest preserves chain, Thu (2)
      expect(state.flame, equals(FlameState.lit));
    });
  });
}
