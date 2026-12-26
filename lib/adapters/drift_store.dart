import 'dart:async';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import '../ports/training_store.dart';

// Tables definition without code generation requirement for maximum portability & zero-codegen build pass
class WorkoutSetsTable extends Table {
  TextColumn get id => text()();
  TextColumn get dateString => text()();
  TextColumn get exerciseId => text()();
  IntColumn get count => integer()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class DayGoalsTable extends Table {
  TextColumn get dateString => text()();
  IntColumn get goalPush => integer()();
  IntColumn get goalPull => integer()();

  @override
  Set<Column> get primaryKey => {dateString};
}

class UserSettingsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get initialPushGoal => integer().withDefault(const Constant(20))();
  IntColumn get initialPullGoal => integer().withDefault(const Constant(5))();
  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();
  TextColumn get restWeekdaysCsv =>
      text().withDefault(const Constant('3,7'))();
  TextColumn get anchorTime =>
      text().withDefault(const Constant('18:00'))();
}

class PlannedRestDaysTable extends Table {
  TextColumn get dateString => text()();

  @override
  Set<Column> get primaryKey => {dateString};
}

/// Production Drift-backed TrainingStore implementation.
class DriftTrainingStore implements TrainingStore {
  final QueryExecutor executor;
  late final GeneratedDatabase db;

  DriftTrainingStore(this.executor) {
    db = _Database(executor);
  }

  @override
  Future<void> init() async {
    // Database initializes tables on first query through Drift schema engine
  }

  @override
  Future<String> saveSet({
    required CivilDate date,
    required String exerciseId,
    required int count,
  }) async {
    final id = 'set_${DateTime.now().microsecondsSinceEpoch}';
    final customDb = db as _Database;
    await customDb.into(customDb.workoutSetsTable).insert(
          RawValuesInsertable({
            'id': Variable<String>(id),
            'date_string': Variable<String>(date.toString()),
            'exercise_id': Variable<String>(exerciseId),
            'count': Variable<int>(count),
            'created_at': Variable<DateTime>(DateTime.now().toUtc()),
          }),
        );
    return id;
  }

  @override
  Future<void> deleteSet(String setId) async {
    final customDb = db as _Database;
    await (customDb.delete(customDb.workoutSetsTable)
          ..where((tbl) => tbl.id.equals(setId)))
        .go();
  }

  @override
  Future<List<WorkoutSet>> getSetsForDate(CivilDate date) async {
    final customDb = db as _Database;
    final rows = await (customDb.select(customDb.workoutSetsTable)
          ..where((tbl) => tbl.dateString.equals(date.toString()))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.createdAt)]))
        .get();

    return rows.map((row) {
      final exerciseId = row.read<String>('exercise_id');
      final count = row.read<int>('count');
      return WorkoutSet(exerciseId: exerciseId, count: count);
    }).toList();
  }

  @override
  Future<Map<CivilDate, DayLog>> getAllLogs() async {
    final customDb = db as _Database;
    final allSets = await customDb.select(customDb.workoutSetsTable).get();
    final allGoals = await customDb.select(customDb.dayGoalsTable).get();
    final settings = await getUserSettings();

    final Map<CivilDate, List<WorkoutSet>> groupedSets = {};
    for (final row in allSets) {
      final dateStr = row.read<String>('date_string');
      final parts = dateStr.split('-');
      if (parts.length == 3) {
        final date = CivilDate(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
        final exerciseId = row.read<String>('exercise_id');
        final count = row.read<int>('count');
        groupedSets.putIfAbsent(date, () => []).add(
              WorkoutSet(exerciseId: exerciseId, count: count),
            );
      }
    }

    final Map<CivilDate, DayGoal> goalsMap = {};
    for (final row in allGoals) {
      final dateStr = row.read<String>('date_string');
      final parts = dateStr.split('-');
      if (parts.length == 3) {
        final date = CivilDate(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
        goalsMap[date] = DayGoal(
          goalPush: row.read<int>('goal_push'),
          goalPull: row.read<int>('goal_pull'),
        );
      }
    }

    final Map<CivilDate, DayLog> logs = {};
    for (final entry in groupedSets.entries) {
      final date = entry.key;
      final goal = goalsMap[date] ??
          DayGoal(
            goalPush: settings.initialPushGoal,
            goalPull: settings.initialPullGoal,
          );
      logs[date] = DayLog(
        date: date,
        sets: entry.value,
        goalPush: goal.goalPush,
        goalPull: goal.goalPull,
      );
    }

    return logs;
  }

  @override
  Stream<Map<CivilDate, DayLog>> watchAllLogs() {
    final customDb = db as _Database;
    // Listen to changes in workout sets table and recompute
    return customDb.select(customDb.workoutSetsTable).watch().asyncMap((_) async {
      return getAllLogs();
    });
  }

  @override
  Future<DayGoal> getGoalForDate(CivilDate date) async {
    final customDb = db as _Database;
    final row = await (customDb.select(customDb.dayGoalsTable)
          ..where((tbl) => tbl.dateString.equals(date.toString())))
        .getSingleOrNull();

    if (row != null) {
      return DayGoal(
        goalPush: row.read<int>('goal_push'),
        goalPull: row.read<int>('goal_pull'),
      );
    }

    final settings = await getUserSettings();
    return DayGoal(
      goalPush: settings.initialPushGoal,
      goalPull: settings.initialPullGoal,
    );
  }

  @override
  Future<void> setGoal({
    required CivilDate date,
    required int goalPush,
    required int goalPull,
  }) async {
    final customDb = db as _Database;
    await customDb.into(customDb.dayGoalsTable).insertOnConflictUpdate(
          RawValuesInsertable({
            'date_string': Variable<String>(date.toString()),
            'goal_push': Variable<int>(goalPush),
            'goal_pull': Variable<int>(goalPull),
          }),
        );
  }

  @override
  Future<Set<CivilDate>> getPlannedRestDays() async {
    final customDb = db as _Database;
    final rows = await customDb.select(customDb.plannedRestDaysTable).get();
    final Set<CivilDate> result = {};
    for (final row in rows) {
      final parts = row.read<String>('date_string').split('-');
      if (parts.length == 3) {
        result.add(CivilDate(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        ));
      }
    }
    return result;
  }

  @override
  Future<void> setPlannedRestDays(Set<CivilDate> restDays) async {
    final customDb = db as _Database;
    await customDb.delete(customDb.plannedRestDaysTable).go();
    for (final day in restDays) {
      await customDb.into(customDb.plannedRestDaysTable).insert(
            RawValuesInsertable({
              'date_string': Variable<String>(day.toString()),
            }),
          );
    }
  }

  @override
  Future<UserSettings> getUserSettings() async {
    final customDb = db as _Database;
    final row = await (customDb.select(customDb.userSettingsTable)
          ..where((tbl) => tbl.id.equals(1)))
        .getSingleOrNull();

    if (row == null) {
      return const UserSettings();
    }

    final restWeekdaysCsv = row.read<String>('rest_weekdays_csv');
    final restWeekdays = restWeekdaysCsv
        .split(',')
        .where((s) => s.isNotEmpty)
        .map(int.parse)
        .toSet();

    return UserSettings(
      initialPushGoal: row.read<int>('initial_push_goal'),
      initialPullGoal: row.read<int>('initial_pull_goal'),
      onboardingCompleted: row.read<bool>('onboarding_completed'),
      restWeekdays: restWeekdays,
      anchorTime: row.read<String>('anchor_time'),
    );
  }

  @override
  Future<void> saveUserSettings(UserSettings settings) async {
    final customDb = db as _Database;
    final restCsv = settings.restWeekdays.join(',');
    await customDb.into(customDb.userSettingsTable).insertOnConflictUpdate(
          RawValuesInsertable({
            'id': const Variable<int>(1),
            'initial_push_goal': Variable<int>(settings.initialPushGoal),
            'initial_pull_goal': Variable<int>(settings.initialPullGoal),
            'onboarding_completed': Variable<bool>(settings.onboardingCompleted),
            'rest_weekdays_csv': Variable<String>(restCsv),
            'anchor_time': Variable<String>(settings.anchorTime),
          }),
        );
  }

  @override
  Future<void> close() async {
    await db.close();
  }
}

class _Database extends GeneratedDatabase {
  _Database(super.e);

  late final WorkoutSetsTable workoutSetsTable = WorkoutSetsTable();
  late final DayGoalsTable dayGoalsTable = DayGoalsTable();
  late final UserSettingsTable userSettingsTable = UserSettingsTable();
  late final PlannedRestDaysTable plannedRestDaysTable = PlannedRestDaysTable();

  @override
  List<TableInfo> get allTables => [
        workoutSetsTable,
        dayGoalsTable,
        userSettingsTable,
        plannedRestDaysTable,
      ];

  @override
  int get schemaVersion => 1;
}
