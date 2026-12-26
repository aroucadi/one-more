import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../ports/training_store.dart';
import 'training_providers.dart';
import 'undo_notifier.dart';

class LoggingCardState {
  final ExerciseCategory selectedCategory;
  final String selectedExerciseId;
  final int repCount;
  final bool isSubmitting;

  const LoggingCardState({
    this.selectedCategory = ExerciseCategory.push,
    this.selectedExerciseId = 'push_std',
    this.repCount = 10,
    this.isSubmitting = false,
  });

  LoggingCardState copyWith({
    ExerciseCategory? selectedCategory,
    String? selectedExerciseId,
    int? repCount,
    bool? isSubmitting,
  }) {
    return LoggingCardState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedExerciseId: selectedExerciseId ?? this.selectedExerciseId,
      repCount: repCount ?? this.repCount,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class LoggingCardNotifier extends StateNotifier<LoggingCardState> {
  final TrainingStore _store;
  final Ref _ref;

  LoggingCardNotifier(this._store, this._ref) : super(const LoggingCardState());

  void setCategory(ExerciseCategory category) {
    if (state.selectedCategory == category) return;
    final defaultId = category == ExerciseCategory.push ? 'push_std' : 'pull_deadhang';
    final defaultReps = category == ExerciseCategory.push ? 10 : 3;
    state = state.copyWith(
      selectedCategory: category,
      selectedExerciseId: defaultId,
      repCount: defaultReps,
    );
  }

  void setExercise(String exerciseId) {
    final exercise = exerciseCatalogue[exerciseId];
    if (exercise != null) {
      state = state.copyWith(
        selectedCategory: exercise.category,
        selectedExerciseId: exerciseId,
      );
    }
  }

  void adjustReps(int delta) {
    final newCount = (state.repCount + delta).clamp(1, 200);
    state = state.copyWith(repCount: newCount);
  }

  void setReps(int reps) {
    final clamped = reps.clamp(1, 200);
    state = state.copyWith(repCount: clamped);
  }

  /// Logs the currently configured reps.
  Future<String?> logCurrentReps() async {
    return _executeLog(state.selectedExerciseId, state.repCount);
  }

  /// "Do 1 Now" Limiter Break button for friction-free micro-habits.
  Future<String?> logOneNow() async {
    return _executeLog(state.selectedExerciseId, 1);
  }

  Future<String?> _executeLog(String exerciseId, int count) async {
    if (state.isSubmitting) return null;
    state = state.copyWith(isSubmitting: true);

    try {
      final today = _ref.read(todayDateProvider);
      final setId = await _store.saveSet(
        date: today,
        exerciseId: exerciseId,
        count: count,
      );

      final loggedSet = WorkoutSet(exerciseId: exerciseId, count: count);
      _ref.read(undoProvider.notifier).registerLoggedSet(
            setId: setId,
            set: loggedSet,
          );

      state = state.copyWith(isSubmitting: false);
      return setId;
    } catch (e) {
      state = state.copyWith(isSubmitting: false);
      rethrow;
    }
  }
}

final loggingCardProvider =
    StateNotifierProvider<LoggingCardNotifier, LoggingCardState>((ref) {
  final store = ref.watch(trainingStoreProvider);
  return LoggingCardNotifier(store, ref);
});
