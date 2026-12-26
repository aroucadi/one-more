import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_more/adapters/in_memory_training_store.dart';
import 'package:one_more/ports/training_store.dart';
import 'package:one_more/state/undo_notifier.dart';

void main() {
  group('UndoNotifier Grace Window Tests', () {
    late TrainingStore store;
    late UndoNotifier notifier;
    final testDate = CivilDate(2026, 12, 26);

    setUp(() async {
      store = InMemoryTrainingStore();
      await store.init();
      notifier = UndoNotifier(store);
    });

    tearDown(() {
      notifier.dispose();
    });

    test('initial state has canUndo false and 0 seconds remaining', () {
      expect(notifier.state.canUndo, isFalse);
      expect(notifier.state.secondsRemaining, equals(0));
      expect(notifier.state.lastSetId, isNull);
    });

    test('registerLoggedSet activates 6-second window with set metadata', () async {
      const set = WorkoutSet(exerciseId: 'push_std', count: 12);
      notifier.registerLoggedSet(setId: 'test-uuid-1', set: set);

      expect(notifier.state.canUndo, isTrue);
      expect(notifier.state.secondsRemaining, equals(6));
      expect(notifier.state.lastSetId, equals('test-uuid-1'));
      expect(notifier.state.lastSet, equals(set));
    });

    test('undo() removes set from store and clears undo state', () async {
      final setId = await store.saveSet(
        date: testDate,
        exerciseId: 'push_std',
        count: 10,
      );

      notifier.registerLoggedSet(
        setId: setId,
        set: const WorkoutSet(exerciseId: 'push_std', count: 10),
      );

      final undone = await notifier.undo();
      expect(undone, isTrue);
      expect(notifier.state.canUndo, isFalse);

      final sets = await store.getSetsForDate(testDate);
      expect(sets, isEmpty);
    });

    test('dismiss() cancels undo window without deleting set from store', () async {
      final setId = await store.saveSet(
        date: testDate,
        exerciseId: 'push_std',
        count: 10,
      );

      notifier.registerLoggedSet(
        setId: setId,
        set: const WorkoutSet(exerciseId: 'push_std', count: 10),
      );

      notifier.dismiss();
      expect(notifier.state.canUndo, isFalse);

      // Set should still exist in store
      final sets = await store.getSetsForDate(testDate);
      expect(sets.length, equals(1));
    });
  });
}
