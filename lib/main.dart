import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'adapters/drift_store.dart';
import 'adapters/in_memory_training_store.dart';
import 'ports/training_store.dart';
import 'state/training_providers.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/theme/manga_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  TrainingStore store;
  try {
    store = DriftTrainingStore();
    await store.init();
  } catch (e) {
    if (kDebugMode) {
      debugPrint('DriftStore initialization failed, falling back to InMemory: $e');
    }
    store = InMemoryTrainingStore();
    await store.init();
  }

  runApp(
    ProviderScope(
      overrides: [
        trainingStoreProvider.overrideWithValue(store),
      ],
      child: const OneMoreApp(),
    ),
  );
}

/// Root Application Widget for ONE MORE.
class OneMoreApp extends ConsumerWidget {
  const OneMoreApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(userSettingsProvider);

    return MaterialApp(
      title: 'ONE MORE',
      debugShowCheckedModeBanner: false,
      theme: MangaTheme.darkTheme,
      home: settingsAsync.when(
        data: (settings) {
          if (!settings.onboardingCompleted) {
            return const OnboardingScreen();
          }
          return const HomeScreen();
        },
        loading: () => const Scaffold(
          backgroundColor: MangaTheme.inkDark,
          body: Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(MangaTheme.flameLit),
            ),
          ),
        ),
        error: (_, __) => const HomeScreen(),
      ),
    );
  }
}
