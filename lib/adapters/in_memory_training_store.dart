import 'dart:async';
import 'package:domain/domain.dart';
import '../ports/training_store.dart';

class _StoredSet {
  final String id;
  final CivilDate date;
  final String exerciseId;
  final int count;
  final DateTime createdAt;

  _StoredSet({
    required this.id,
    required this.date,
    required this.exerciseId,
    required this.count,
    required this.createdAt,
  });
}

/// In-memory implementation of [TrainingStore] for unit testing and headless CI.
class InMemoryTrainingStore implements TrainingStore {
  final List<_StoredSet> _sets = [];
  final Map<CivilDate, DayGoal> _goals = {};
  final Set<CivilDate> _plannedRestDays = {};
  UserSettings _settings = const UserSettings();
  int _counter = 0;

  final StreamController<Map<CivilDate, DayLog>> _logsStreamController =
      StreamController<Map<CivilDate, DayLog>>.broadcast();

  @override
  Future<void> init() async {}

  @override
  Future<String> saveSet({
    required CivilDate date,
    required String exerciseId,
    required int count,
  }) async {
    _counter++;
    final id = 'set_$_counter';
    _sets.add(_StoredSet(
      id: id,
      date: date,
      exerciseId: exerciseId,
      count: count,
      createdAt: DateTime.now().toUtc(),
    ));
    _notify();
    return id;
  }

  @override
  Future<void> deleteSet(String setId) async {
    _sets.removeWhere((s) => s.id == setId);
    _notify();
  }

  @override
  Future<List<WorkoutSet>> getSetsForDate(CivilDate date) async {
    return _sets
        .where((s) => s.date == date)
        .map((s) => WorkoutSet(exerciseId: s.exerciseId, count: s.count))
        .toList();
  }

  Map<CivilDate, DayLog> _buildAllLogs() {
    final Map<CivilDate, List<WorkoutSet>> groupedSets = {};
    for (final s in _sets) {
      groupedSets.putIfAbsent(s.date, () => []).add(
            WorkoutSet(exerciseId: s.exerciseId, count: s.count),
          );
    }

    final Map<CivilDate, DayLog> result = {};

    // Populate all dates with sets
    for (final entry in groupedSets.entries) {
      final date = entry.key;
      final sets = entry.value;
      final goal = _goals[date] ??
          DayGoal(
            goalPush: _settings.initialPushGoal,
            goalPull: _settings.initialPullGoal,
          );
      result[date] = DayLog(
        date: date,
        sets: sets,
        goalPush: goal.goalPush,
        goalPull: goal.goalPull,
      );
    }

    // Populate dates with explicit goals but no sets
    for (final entry in _goals.entries) {
      final date = entry.key;
      if (!result.containsKey(date)) {
        result[date] = DayLog(
          date: date,
          sets: const [],
          goalPush: entry.value.goalPush,
          goalPull: entry.value.goalPull,
        );
      }
    }

    return result;
  }

  void _notify() {
    if (!_logsStreamController.isClosed) {
      _logsStreamController.add(_buildAllLogs());
    }
  }

  @override
  Future<Map<CivilDate, DayLog>> getAllLogs() async {
    return _buildAllLogs();
  }

  @override
  Stream<Map<CivilDate, DayLog>> watchAllLogs() {
    // Emit current state immediately, then stream subsequent changes
    final controller = StreamController<Map<CivilDate, DayLog>>();
    controller.add(_buildAllLogs());
    final sub = _logsStreamController.stream.listen((event) {
      if (!controller.isClosed) {
        controller.add(event);
      }
    });
    controller.onCancel = () {
      sub.cancel();
      controller.close();
    };
    return controller.stream;
  }

  @override
  Future<DayGoal> getGoalForDate(CivilDate date) async {
    return _goals[date] ??
        DayGoal(
          goalPush: _settings.initialPushGoal,
          goalPull: _settings.initialPullGoal,
        );
  }

  @override
  Future<void> setGoal({
    required CivilDate date,
    required int goalPush,
    required int goalPull,
  }) async {
    _goals[date] = DayGoal(goalPush: goalPush, goalPull: goalPull);
    _notify();
  }

  @override
  Future<Set<CivilDate>> getPlannedRestDays() async {
    return Set.unmodifiable(_plannedRestDays);
  }

  @override
  Future<void> setPlannedRestDays(Set<CivilDate> restDays) async {
    _plannedRestDays.clear();
    _plannedRestDays.addAll(restDays);
    _notify();
  }

  @override
  Future<UserSettings> getUserSettings() async {
    return _settings;
  }

  @override
  Future<void> saveUserSettings(UserSettings settings) async {
    _settings = settings;
    _notify();
  }

  @override
  Future<void> close() async {
    await _logsStreamController.close();
  }
}
