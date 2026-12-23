import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('Adversarial Audit Regressions (PR #11)', () {
    test('[MATH-01] exerciseCatalogue contains all 28 Spec §6 variants (12 push, 16 pull)', () {
      expect(exerciseCatalogue.length, 28);
      final push = exerciseCatalogue.values
          .where((e) => e.category == ExerciseCategory.push)
          .toList();
      final pull = exerciseCatalogue.values
          .where((e) => e.category == ExerciseCategory.pull)
          .toList();
      expect(push.length, 12);
      expect(pull.length, 16);
      expect(exerciseCatalogue['pull_towel']?.weight, 5);
      expect(exerciseCatalogue['pull_chest']?.weight, 6);
      expect(exerciseCatalogue['pull_lsit']?.weight, 6);
      expect(exerciseCatalogue['pull_archer']?.weight, 7);
      expect(exerciseCatalogue['pull_muscle_up']?.weight, 8);
    });

    test('[MATH-02] clamps goalPush <= 0 to 1 and prevents 64-bit rep/goal overflow', () {
      const date = CivilDate(2026, 3, 15);
      final zeroGoalLog = DayLog(
        date: date,
        goalPush: 0,
        goalPull: 5,
        sets: const [WorkoutSet(exerciseId: 'pull_over', count: 5)],
      );
      // Missing mandatory effectiveGoalPush == 1 must award 1 star, never 2.
      expect(zeroGoalLog.goalXP, 22);
      expect(zeroGoalLog.stars, 1);

      final extremeLog = DayLog(
        date: date,
        goalPush: 1000000,
        goalPull: 1000000,
        sets: const [
          WorkoutSet(exerciseId: 'pull_muscle_up', count: 1 << 60),
          WorkoutSet(exerciseId: 'push_one_arm', count: 1 << 60),
        ],
      );
      expect(extremeLog.totalPullReps, maxDailyReps);
      expect(extremeLog.totalPushReps, 0);
      expect(extremeLog.repXP, maxDailyReps * 8);
      expect(extremeLog.dayXP, greaterThan(0));
      expect(extremeLog.trained, isTrue);
    });

    test('[BUG-02/03] CivilDate rejects rollover dates, formats negative years, and matches epoch', () {
      expect(const CivilDate(1970, 1, 1).dayIndex, 0);
      expect(CivilDate.fromDayIndex(0), const CivilDate(1970, 1, 1));
      expect(const CivilDate(1970, 1, 1).weekday, 4); // Thursday
      expect(const CivilDate(-1, 1, 1).toString(), '-0001-01-01');
      expect(CivilDate.tryParse('2025-02-29'), isNull);
      expect(() => CivilDate.validated(2026, 1, 35), throwsArgumentError);
    });

    test('[SYS-01 & MATH-04] evaluateStreak runs in O(|D| log |D|) across millennia and ignores mismatched keys', () {
      const ancient = CivilDate(1, 1, 1);
      const today = CivilDate(2026, 12, 31);
      final logs = <CivilDate, DayLog>{
        ancient: DayLog(
          date: ancient,
          goalPush: 10,
          goalPull: 0,
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
        ),
        // Mismatched map key vs log.date must be ignored
        today.addDays(-1): DayLog(
          date: today,
          goalPush: 10,
          goalPull: 0,
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
        ),
        today: DayLog(
          date: today,
          goalPush: 10,
          goalPull: 0,
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
        ),
      };

      final sw = Stopwatch()..start();
      final streak = evaluateStreak(logs: logs, asOfDate: today);
      final prog = evaluateProgression(logs: logs, asOfDate: today);
      sw.stop();

      expect(streak, const StreakState(chain: 1, miss: 0, flame: FlameState.lit));
      expect(prog.trainedDays, 2); // Mismatched entry ignored, never double-counted
      expect(sw.elapsedMilliseconds, lessThan(50));
    });
  });
}
