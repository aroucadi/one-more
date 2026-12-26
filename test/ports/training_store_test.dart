import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_more/adapters/in_memory_training_store.dart';
import 'package:one_more/ports/training_store.dart';

void main() {
  group('InMemoryTrainingStore Contract Tests', () {
    late TrainingStore store;
    final testDate = CivilDate(2026, 12, 26);

    setUp(() async {
      store = InMemoryTrainingStore();
      await store.init();
    });

    test('initial state has empty logs and default user settings', () async {
      final logs = await store.getAllLogs();
      expect(logs, isEmpty);

      final settings = await store.getUserSettings();
      expect(settings.onboardingCompleted, isFalse);
      expect(settings.initialPushGoal, equals(20));
      expect(settings.initialPullGoal, equals(5));
      expect(settings.restWeekdays, containsAll({3, 7}));
    });

    test('saving push and pull sets updates day log correctly', () async {
      final id1 = await store.saveSet(
        date: testDate,
        exerciseId: 'push_std',
        count: 15,
      );
      expect(id1, isNotEmpty);

      final id2 = await store.saveSet(
        date: testDate,
        exerciseId: 'pull_deadhang',
        count: 5,
      );
      expect(id2, isNotEmpty);

      final logs = await store.getAllLogs();
      final dayLog = logs[testDate];
      expect(dayLog, isNotNull);
      expect(dayLog!.totalPushReps, equals(15));
      expect(dayLog.totalPullReps, equals(5));
      expect(dayLog.trained, isTrue);

      final sets = await store.getSetsForDate(testDate);
      expect(sets.length, equals(2));
      expect(sets[0].exerciseId, equals('push_std'));
      expect(sets[0].count, equals(15));
      expect(sets[1].exerciseId, equals('pull_deadhang'));
      expect(sets[1].count, equals(5));
    });

    test('deleting a set rolls back volume from the day log', () async {
      final setId = await store.saveSet(
        date: testDate,
        exerciseId: 'push_std',
        count: 20,
      );

      var logs = await store.getAllLogs();
      expect(logs[testDate]!.totalPushReps, equals(20));

      await store.deleteSet(setId);

      logs = await store.getAllLogs();
      expect(logs[testDate]!.totalPushReps, equals(0));
      expect(logs[testDate]!.trained, isFalse);
    });

    test('watchAllLogs streams reactive updates on save and delete', () async {
      final stream = store.watchAllLogs();

      expect(
        stream,
        emitsInOrder([
          isEmpty,
          predicate<Map<CivilDate, DayLog>>((logs) =>
              logs.containsKey(testDate) && logs[testDate]!.totalPushReps == 10),
          predicate<Map<CivilDate, DayLog>>((logs) =>
              logs.containsKey(testDate) && logs[testDate]!.totalPushReps == 0),
        ]),
      );

      final setId = await store.saveSet(
        date: testDate,
        exerciseId: 'push_std',
        count: 10,
      );

      await store.deleteSet(setId);
    });

    test('custom daily goals update dayLog goal limits', () async {
      await store.setGoal(
        date: testDate,
        goalPush: 50,
        goalPull: 25,
      );

      final goal = await store.getGoalForDate(testDate);
      expect(goal, isNotNull);
      expect(goal!.goalPush, equals(50));
      expect(goal.goalPull, equals(25));

      await store.saveSet(
        date: testDate,
        exerciseId: 'push_std',
        count: 10,
      );

      final logs = await store.getAllLogs();
      expect(logs[testDate]!.effectiveGoalPush, equals(50));
      expect(logs[testDate]!.effectiveGoalPull, equals(25));
    });

    test('saving user settings persists updated values', () async {
      const updated = UserSettings(
        initialPushGoal: 35,
        initialPullGoal: 10,
        onboardingCompleted: true,
        restWeekdays: {2, 6},
        anchorTime: '19:30',
      );

      await store.saveUserSettings(updated);
      final retrieved = await store.getUserSettings();

      expect(retrieved.initialPushGoal, equals(35));
      expect(retrieved.initialPullGoal, equals(10));
      expect(retrieved.onboardingCompleted, isTrue);
      expect(retrieved.restWeekdays, equals({2, 6}));
      expect(retrieved.anchorTime, equals('19:30'));
    });
  });
}
