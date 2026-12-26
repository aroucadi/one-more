import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_more/adapters/in_memory_training_store.dart';
import 'package:one_more/ports/training_store.dart';
import 'package:one_more/state/training_providers.dart';
import 'package:one_more/ui/screens/home_screen.dart';
import 'package:one_more/ui/theme/manga_theme.dart';

void main() {
  group('HomeScreen Dashboard Tests', () {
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
          home: const HomeScreen(),
        ),
      );
    }

    testWidgets('renders all core dashboard components', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Brand
      expect(find.text('ONE'), findsOneWidget);
      expect(find.text('MORE'), findsOneWidget);

      // Rings
      expect(find.text('DAILY MOVEMENT ENGINE'), findsOneWidget);

      // Boss Card
      expect(find.text('GOLIATH OF INERTIA'), findsOneWidget);

      // Logging Card
      expect(find.text('LOG SET'), findsOneWidget);
    });

    testWidgets('logged sets are displayed in the activity feed',
        (tester) async {
      await store.saveSet(
        date: testDate,
        exerciseId: 'push_std',
        count: 25,
      );

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('TODAY\'S LOGGED SETS'), findsOneWidget);
      expect(find.text('Standard Push-up'), findsOneWidget);
      expect(find.text('+25 reps'), findsOneWidget);
    });
  });
}
