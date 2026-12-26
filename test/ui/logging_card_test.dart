import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_more/adapters/in_memory_training_store.dart';
import 'package:one_more/ports/training_store.dart';
import 'package:one_more/state/training_providers.dart';
import 'package:one_more/ui/components/logging_card.dart';
import 'package:one_more/ui/theme/manga_theme.dart';

void main() {
  group('LoggingCard Widget Tests', () {
    late TrainingStore store;
    final testDate = CivilDate(2026, 12, 26);

    setUp(() async {
      store = InMemoryTrainingStore();
      await store.init();
    });

    Widget createWidgetUnderTest() {
      return ProviderScope(
        overrides: [
          trainingStoreProvider.overrideWithValue(store),
          todayDateProvider.overrideWithValue(testDate),
        ],
        child: MaterialApp(
          theme: MangaTheme.darkTheme,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: LoggingCard(),
            ),
          ),
        ),
      );
    }

    testWidgets('renders category tabs, stepper buttons, and action triggers',
        (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('LOG SET'), findsOneWidget);
      expect(find.text('PUSH'), findsOneWidget);
      expect(find.text('PULL'), findsOneWidget);
      expect(find.text('LOG 10 REPS'), findsOneWidget);
      expect(find.text('DO 1 NOW'), findsOneWidget);

      expect(find.text('+1'), findsOneWidget);
      expect(find.text('+5'), findsOneWidget);
      expect(find.text('-1'), findsOneWidget);
    });

    testWidgets('tapping +5 chip increments the rep count display',
        (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('10'), findsOneWidget);

      await tester.tap(find.text('+5'));
      await tester.pumpAndSettle();

      expect(find.text('15'), findsOneWidget);
      expect(find.text('LOG 15 REPS'), findsOneWidget);
    });

    testWidgets('switching category to PULL updates exercise variants',
        (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.text('PULL'));
      await tester.pumpAndSettle();

      expect(find.text('Dead Hang'), findsOneWidget);
    });

    testWidgets('tapping DO 1 NOW logs 1 rep and displays the 6s undo banner',
        (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.text('DO 1 NOW'));
      await tester.pumpAndSettle();

      // Check set saved in store
      final sets = await store.getSetsForDate(testDate);
      expect(sets.length, equals(1));
      expect(sets.first.count, equals(1));

      // Undo banner should now be visible
      expect(find.text('UNDO'), findsOneWidget);

      // Tap UNDO
      await tester.tap(find.text('UNDO'));
      await tester.pumpAndSettle();

      // Check set was rolled back
      final afterUndoSets = await store.getSetsForDate(testDate);
      expect(afterUndoSets, isEmpty);
    });
  });
}
