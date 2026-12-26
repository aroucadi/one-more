import 'dart:async';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../ports/training_store.dart';

/// Injected TrainingStore provider. Overridden in main() with Drift or InMemory.
final trainingStoreProvider = Provider<TrainingStore>((ref) {
  throw UnimplementedError('trainingStoreProvider must be overridden');
});

/// Current civil date provider.
final todayDateProvider = Provider<CivilDate>((ref) {
  final now = DateTime.now().toUtc();
  return CivilDate(now.year, now.month, now.day);
});

/// Real-time stream of all historical daily training logs.
final allLogsStreamProvider = StreamProvider<Map<CivilDate, DayLog>>((ref) {
  final store = ref.watch(trainingStoreProvider);
  return store.watchAllLogs();
});

/// User settings provider.
final userSettingsProvider =
    StateNotifierProvider<UserSettingsNotifier, AsyncValue<UserSettings>>((ref) {
  final store = ref.watch(trainingStoreProvider);
  return UserSettingsNotifier(store);
});

class UserSettingsNotifier extends StateNotifier<AsyncValue<UserSettings>> {
  final TrainingStore _store;

  UserSettingsNotifier(this._store) : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final settings = await _store.getUserSettings();
      state = AsyncValue.data(settings);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateSettings(UserSettings newSettings) async {
    state = AsyncValue.data(newSettings);
    await _store.saveUserSettings(newSettings);
  }

  Future<void> completeOnboarding({
    required int pushGoal,
    required int pullGoal,
    required Set<int> restDays,
  }) async {
    final current = state.value ?? const UserSettings();
    final updated = current.copyWith(
      initialPushGoal: pushGoal,
      initialPullGoal: pullGoal,
      onboardingCompleted: true,
      restWeekdays: restDays,
    );
    state = AsyncValue.data(updated);
    await _store.saveUserSettings(updated);
  }
}

/// Today's DayLog provider.
final todayLogProvider = Provider<DayLog>((ref) {
  final today = ref.watch(todayDateProvider);
  final allLogsAsync = ref.watch(allLogsStreamProvider);
  final settingsAsync = ref.watch(userSettingsProvider);

  final defaultPush = settingsAsync.value?.initialPushGoal ?? 20;
  final defaultPull = settingsAsync.value?.initialPullGoal ?? 5;

  return allLogsAsync.when(
    data: (logs) =>
        logs[today] ??
        DayLog(
          date: today,
          sets: const [],
          goalPush: defaultPush,
          goalPull: defaultPull,
        ),
    loading: () => DayLog(
      date: today,
      sets: const [],
      goalPush: defaultPush,
      goalPull: defaultPull,
    ),
    error: (_, __) => DayLog(
      date: today,
      sets: const [],
      goalPush: defaultPush,
      goalPull: defaultPull,
    ),
  );
});

/// Reactive Never Miss Twice Streak State provider.
final streakStateProvider = Provider<StreakState>((ref) {
  final today = ref.watch(todayDateProvider);
  final allLogs = ref.watch(allLogsStreamProvider).value ?? {};
  final settings = ref.watch(userSettingsProvider).value ?? const UserSettings();

  // Project planned rest days from user rest weekdays
  final Set<CivilDate> plannedRestDays = {};
  for (int i = -60; i <= 0; i++) {
    final d = today.addDays(i);
    if (settings.restWeekdays.contains(d.weekday)) {
      plannedRestDays.add(d);
    }
  }

  return evaluateStreak(
    logs: allLogs,
    plannedRestDays: plannedRestDays,
    asOfDate: today,
  );
});

/// Status of the Weekly Boss Monster.
class WeeklyMonsterStatus {
  final int maxHp;
  final int currentDamage;
  final int remainingHp;
  final bool isDefeated;
  final double damagePercentage;

  const WeeklyMonsterStatus({
    required this.maxHp,
    required this.currentDamage,
    required this.remainingHp,
    required this.isDefeated,
    required this.damagePercentage,
  });
}

/// Reactive Weekly Boss Monster Status provider.
final weeklyMonsterProvider = Provider<WeeklyMonsterStatus>((ref) {
  final today = ref.watch(todayDateProvider);
  final allLogs = ref.watch(allLogsStreamProvider).value ?? {};

  // Find Monday of the current week (weekday 1)
  final daysSinceMonday = today.weekday - 1;
  final monday = today.addDays(-daysSinceMonday);

  final weekDamage = WeeklyMonster.calculateWeekDamage(
    monday: monday,
    logs: allLogs,
    asOfDate: today,
  );

  final remaining = (WeeklyMonster.maxHp - weekDamage).clamp(0, WeeklyMonster.maxHp);
  final defeated = weekDamage >= WeeklyMonster.maxHp;
  final pct = (weekDamage / WeeklyMonster.maxHp).clamp(0.0, 1.0);

  return WeeklyMonsterStatus(
    maxHp: WeeklyMonster.maxHp,
    currentDamage: weekDamage,
    remainingHp: remaining,
    isDefeated: defeated,
    damagePercentage: pct,
  );
});

/// Overall user progression stats.
class ProgressionStats {
  final int totalXP;
  final int level;
  final Rank rank;
  final int totalPushReps;
  final int totalPullReps;
  final int totalDaysTrained;

  const ProgressionStats({
    required this.totalXP,
    required this.level,
    required this.rank,
    required this.totalPushReps,
    required this.totalPullReps,
    required this.totalDaysTrained,
  });
}

/// Reactive Progression provider computing cumulative XP, level, and rank.
final progressionProvider = Provider<ProgressionStats>((ref) {
  final allLogs = ref.watch(allLogsStreamProvider).value ?? {};

  int totalXP = 0;
  int pushReps = 0;
  int pullReps = 0;
  int trainedDays = 0;

  for (final log in allLogs.values) {
    if (log.trained) {
      trainedDays++;
      totalXP += log.dayXP;
      pushReps += log.totalPushReps;
      pullReps += log.totalPullReps;
    }
  }

  final level = calculateLevel(totalXP);
  final rank = calculateRank(level);

  return ProgressionStats(
    totalXP: totalXP,
    level: level,
    rank: rank,
    totalPushReps: pushReps,
    totalPullReps: pullReps,
    totalDaysTrained: trainedDays,
  );
});
