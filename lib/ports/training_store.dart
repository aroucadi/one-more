import 'package:domain/domain.dart';

/// User-configured goals for a specific civil date.
class DayGoal {
  final int goalPush;
  final int goalPull;

  const DayGoal({required this.goalPush, required this.goalPull});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DayGoal &&
          runtimeType == other.runtimeType &&
          goalPush == other.goalPush &&
          goalPull == other.goalPull;

  @override
  int get hashCode => Object.hash(goalPush, goalPull);
}

/// Core persistent user settings and preferences.
class UserSettings {
  final int initialPushGoal;
  final int initialPullGoal;
  final bool onboardingCompleted;
  final Set<int> restWeekdays; // 1 = Monday, 7 = Sunday
  final String anchorTime;

  const UserSettings({
    this.initialPushGoal = 20,
    this.initialPullGoal = 5,
    this.onboardingCompleted = false,
    this.restWeekdays = const {3, 7}, // Wednesday, Sunday default
    this.anchorTime = '18:00',
  });

  UserSettings copyWith({
    int? initialPushGoal,
    int? initialPullGoal,
    bool? onboardingCompleted,
    Set<int>? restWeekdays,
    String? anchorTime,
  }) {
    return UserSettings(
      initialPushGoal: initialPushGoal ?? this.initialPushGoal,
      initialPullGoal: initialPullGoal ?? this.initialPullGoal,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      restWeekdays: restWeekdays ?? this.restWeekdays,
      anchorTime: anchorTime ?? this.anchorTime,
    );
  }
}

/// Abstract Port for local/cloud training data persistence.
///
/// Decouples pure domain math and Riverpod UI from SQLite / Drift / Firestore.
abstract class TrainingStore {
  /// Initializes the underlying database driver.
  Future<void> init();

  /// Saves an individual workout set for a given [date].
  /// Returns a unique [setId] for rollback / undo capability.
  Future<String> saveSet({
    required CivilDate date,
    required String exerciseId,
    required int count,
  });

  /// Deletes a specific set by its unique [setId] (e.g. within 6-second undo window).
  Future<void> deleteSet(String setId);

  /// Retrieves all logged sets for a given [date].
  Future<List<WorkoutSet>> getSetsForDate(CivilDate date);

  /// Retrieves all aggregated daily logs across history.
  Future<Map<CivilDate, DayLog>> getAllLogs();

  /// Streams updates whenever daily logs change (inserts/deletions).
  Stream<Map<CivilDate, DayLog>> watchAllLogs();

  /// Gets the goal configuration for a given [date].
  Future<DayGoal> getGoalForDate(CivilDate date);

  /// Updates or sets the daily goal for [date].
  Future<void> setGoal({
    required CivilDate date,
    required int goalPush,
    required int goalPull,
  });

  /// Retrieves planned rest days.
  Future<Set<CivilDate>> getPlannedRestDays();

  /// Saves or updates planned rest days.
  Future<void> setPlannedRestDays(Set<CivilDate> restDays);

  /// Loads global user settings.
  Future<UserSettings> getUserSettings();

  /// Saves global user settings.
  Future<void> saveUserSettings(UserSettings settings);

  /// Closes database connections.
  Future<void> close();
}
