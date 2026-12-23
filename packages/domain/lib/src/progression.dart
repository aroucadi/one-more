import 'dart:math' as math;

import 'calendar.dart';
import 'monsters.dart';

/// Maximum counted repetitions per day per Spec §7 to guarantee overflow-free
/// arithmetic across 32-bit, 53-bit (`dart2js`), and 64-bit (Dart VM) runtimes.
const int maxDailyReps = 10000;

/// Minimum effective daily push goal (Spec §5.1, §7).
const int minGoalPush = 1;

/// Minimum effective daily pull goal (Spec §5.1, §7).
const int minGoalPull = 0;

/// Exercise movement category.
enum ExerciseCategory { push, pull }

/// User progression rank derived from level.
enum Rank { spark, ember, flame, blaze, comet, star }

/// Definition of an exercise variant.
final class Exercise {
  final String id;
  final String name;
  final ExerciseCategory category;
  final int weight;

  const Exercise({
    required this.id,
    required this.name,
    required this.category,
    required this.weight,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Exercise &&
          id == other.id &&
          name == other.name &&
          category == other.category &&
          weight == other.weight;

  @override
  int get hashCode => Object.hash(id, name, category, weight);

  @override
  String toString() => 'Exercise($id, $name, $category, W=$weight)';
}

/// A logged set with an exercise ID and completed rep count.
final class WorkoutSet {
  final String exerciseId;
  final int count;

  const WorkoutSet({
    required this.exerciseId,
    required this.count,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutSet &&
          exerciseId == other.exerciseId &&
          count == other.count;

  @override
  int get hashCode => Object.hash(exerciseId, count);

  @override
  String toString() => 'WorkoutSet($exerciseId, $count)';
}

/// Complete canonical 28-exercise catalogue across Push (12) and Pull (16)
/// per ONE_MORE_product_spec.md §6.
const Map<String, Exercise> exerciseCatalogue = {
  // Push variants (12) — W in [1..5]
  'push_wall': Exercise(
    id: 'push_wall',
    name: 'Wall Push-up',
    category: ExerciseCategory.push,
    weight: 1,
  ),
  'push_knee': Exercise(
    id: 'push_knee',
    name: 'Knee Push-up',
    category: ExerciseCategory.push,
    weight: 1,
  ),
  'push_incline': Exercise(
    id: 'push_incline',
    name: 'Incline Push-up',
    category: ExerciseCategory.push,
    weight: 1,
  ),
  'push_std': Exercise(
    id: 'push_std',
    name: 'Standard Push-up',
    category: ExerciseCategory.push,
    weight: 2,
  ),
  'push_wide': Exercise(
    id: 'push_wide',
    name: 'Wide Push-up',
    category: ExerciseCategory.push,
    weight: 2,
  ),
  'push_close': Exercise(
    id: 'push_close',
    name: 'Close Push-up',
    category: ExerciseCategory.push,
    weight: 2,
  ),
  'push_diamond': Exercise(
    id: 'push_diamond',
    name: 'Diamond Push-up',
    category: ExerciseCategory.push,
    weight: 3,
  ),
  'push_decline': Exercise(
    id: 'push_decline',
    name: 'Decline Push-up',
    category: ExerciseCategory.push,
    weight: 3,
  ),
  'push_pike': Exercise(
    id: 'push_pike',
    name: 'Pike Push-up',
    category: ExerciseCategory.push,
    weight: 3,
  ),
  'push_clap': Exercise(
    id: 'push_clap',
    name: 'Clap Push-up',
    category: ExerciseCategory.push,
    weight: 3,
  ),
  'push_archer': Exercise(
    id: 'push_archer',
    name: 'Archer Push-up',
    category: ExerciseCategory.push,
    weight: 4,
  ),
  'push_one_arm': Exercise(
    id: 'push_one_arm',
    name: 'One-Arm Push-up',
    category: ExerciseCategory.push,
    weight: 5,
  ),

  // Pull variants (16) — W in [1..8]
  'pull_hang': Exercise(
    id: 'pull_hang',
    name: 'Dead Hang (3 s = 1 rep)',
    category: ExerciseCategory.pull,
    weight: 1,
  ),
  'pull_towel_hang': Exercise(
    id: 'pull_towel_hang',
    name: 'Towel Hang (2 s = 1 rep)',
    category: ExerciseCategory.pull,
    weight: 2,
  ),
  'pull_row': Exercise(
    id: 'pull_row',
    name: 'Australian Row',
    category: ExerciseCategory.pull,
    weight: 2,
  ),
  'pull_band': Exercise(
    id: 'pull_band',
    name: 'Band Assisted',
    category: ExerciseCategory.pull,
    weight: 2,
  ),
  'pull_negative': Exercise(
    id: 'pull_negative',
    name: 'Negative Pull-up',
    category: ExerciseCategory.pull,
    weight: 3,
  ),
  'pull_over': Exercise(
    id: 'pull_over',
    name: 'Pull-up',
    category: ExerciseCategory.pull,
    weight: 4,
  ),
  'pull_under': Exercise(
    id: 'pull_under',
    name: 'Chin-up',
    category: ExerciseCategory.pull,
    weight: 4,
  ),
  'pull_neutral': Exercise(
    id: 'pull_neutral',
    name: 'Neutral Grip Pull-up',
    category: ExerciseCategory.pull,
    weight: 4,
  ),
  'pull_close': Exercise(
    id: 'pull_close',
    name: 'Close Grip Pull-up',
    category: ExerciseCategory.pull,
    weight: 4,
  ),
  'pull_wide': Exercise(
    id: 'pull_wide',
    name: 'Wide Grip Pull-up',
    category: ExerciseCategory.pull,
    weight: 5,
  ),
  'pull_commando': Exercise(
    id: 'pull_commando',
    name: 'Commando Pull-up',
    category: ExerciseCategory.pull,
    weight: 5,
  ),
  'pull_towel': Exercise(
    id: 'pull_towel',
    name: 'Towel Pull-up',
    category: ExerciseCategory.pull,
    weight: 5,
  ),
  'pull_chest': Exercise(
    id: 'pull_chest',
    name: 'Chest to Bar',
    category: ExerciseCategory.pull,
    weight: 6,
  ),
  'pull_lsit': Exercise(
    id: 'pull_lsit',
    name: 'L-Sit Pull-up',
    category: ExerciseCategory.pull,
    weight: 6,
  ),
  'pull_archer': Exercise(
    id: 'pull_archer',
    name: 'Archer Pull-up',
    category: ExerciseCategory.pull,
    weight: 7,
  ),
  'pull_muscle_up': Exercise(
    id: 'pull_muscle_up',
    name: 'Muscle-up',
    category: ExerciseCategory.pull,
    weight: 8,
  ),
};

int _clampInt(int value, int minVal, int maxVal) {
  if (value < minVal) return minVal;
  if (value > maxVal) return maxVal;
  return value;
}

/// Clamps raw push goal to effective range `[1, maxDailyReps]` per Spec §7.
int effectiveGoalPush(int goalPush) =>
    _clampInt(goalPush, minGoalPush, maxDailyReps);

/// Clamps raw pull goal to effective range `[0, maxDailyReps]` per Spec §7.
int effectiveGoalPull(int goalPull) =>
    _clampInt(goalPull, minGoalPull, maxDailyReps);

final class _DayStats {
  final int pushReps;
  final int pullReps;
  final int repXP;
  final int distinctVariants;

  const _DayStats({
    required this.pushReps,
    required this.pullReps,
    required this.repXP,
    required this.distinctVariants,
  });

  bool get trained => (pushReps + pullReps) > 0;
}

_DayStats _computeDayStats(
  List<WorkoutSet> sets,
  Map<String, Exercise> catalogue,
) {
  var pushReps = 0;
  var pullReps = 0;
  var totalReps = 0;
  var repXP = 0;
  final distinctExercises = <String>{};

  for (final s in sets) {
    if (s.count <= 0) continue;
    final ex = catalogue[s.exerciseId];
    if (ex == null) continue;

    final remaining = maxDailyReps - totalReps;
    if (remaining <= 0) break;

    distinctExercises.add(s.exerciseId);

    // Pre-addition comparison prevents 64-bit two's-complement wraparound.
    final counted = s.count > remaining ? remaining : s.count;
    totalReps += counted;
    if (ex.category == ExerciseCategory.push) {
      pushReps += counted;
    } else {
      pullReps += counted;
    }
    repXP += counted * ex.weight;
  }

  return _DayStats(
    pushReps: pushReps,
    pullReps: pullReps,
    repXP: repXP,
    distinctVariants: distinctExercises.length,
  );
}

/// Daily workout log containing sets and targets.
final class DayLog {
  final CivilDate date;
  final List<WorkoutSet> sets;
  final int goalPush;
  final int goalPull;

  DayLog({
    required this.date,
    List<WorkoutSet>? sets,
    required this.goalPush,
    required this.goalPull,
  }) : sets = sets == null ? const [] : List.unmodifiable(sets);

  int get totalPushReps => totalPushRepsWith(exerciseCatalogue);
  int get totalPullReps => totalPullRepsWith(exerciseCatalogue);
  bool get trained => trainedWith(exerciseCatalogue);
  int get repXP => calculateRepXP(sets, catalogue: exerciseCatalogue);
  int get goalXP => calculateGoalXP(goalPush: goalPush, goalPull: goalPull);
  int get dayXP => calculateDayXP(this, catalogue: exerciseCatalogue);
  int get stars => evaluateStars(this, catalogue: exerciseCatalogue);

  int get dayDamage {
    final stats = _computeDayStats(sets, exerciseCatalogue);
    return calculateDayDamage(
      pushReps: stats.pushReps,
      pullReps: stats.pullReps,
      goalPush: effectiveGoalPush(goalPush),
      goalPull: effectiveGoalPull(goalPull),
    );
  }

  int totalPushRepsWith(Map<String, Exercise> catalogue) =>
      _computeDayStats(sets, catalogue).pushReps;

  int totalPullRepsWith(Map<String, Exercise> catalogue) =>
      _computeDayStats(sets, catalogue).pullReps;

  bool trainedWith(Map<String, Exercise> catalogue) =>
      _computeDayStats(sets, catalogue).trained;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DayLog &&
          date == other.date &&
          goalPush == other.goalPush &&
          goalPull == other.goalPull &&
          _listEquals(sets, other.sets);

  @override
  int get hashCode => Object.hash(
        date,
        goalPush,
        goalPull,
        Object.hashAll(sets),
      );

  static bool _listEquals(List<WorkoutSet> a, List<WorkoutSet> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Calculate Rep XP bounded by [maxDailyReps] total reps/day.
int calculateRepXP(
  List<WorkoutSet> sets, {
  Map<String, Exercise> catalogue = exerciseCatalogue,
}) =>
    _computeDayStats(sets, catalogue).repXP;

/// Calculate Goal XP: `effectiveGoalPush * 2 + effectiveGoalPull * 4`.
int calculateGoalXP({required int goalPush, required int goalPull}) {
  final safePush = effectiveGoalPush(goalPush);
  final safePull = effectiveGoalPull(goalPull);
  return safePush * 2 + safePull * 4;
}

/// Calculate Day XP: `min(repXP, 2 * goalXP) + (trained ? 20 : 0)`.
int calculateDayXP(
  DayLog log, {
  Map<String, Exercise> catalogue = exerciseCatalogue,
}) {
  final stats = _computeDayStats(log.sets, catalogue);
  final goalXP = calculateGoalXP(
    goalPush: log.goalPush,
    goalPull: log.goalPull,
  );
  final capped = math.min(stats.repXP, 2 * goalXP);
  return capped + (stats.trained ? 20 : 0);
}

/// Evaluate stars earned for the day (0, 1, 2, or 3).
int evaluateStars(
  DayLog log, {
  Map<String, Exercise> catalogue = exerciseCatalogue,
}) {
  final stats = _computeDayStats(log.sets, catalogue);
  if (!stats.trained) return 0;

  final effPush = effectiveGoalPush(log.goalPush);
  final effPull = effectiveGoalPull(log.goalPull);
  if (stats.pushReps < effPush || stats.pullReps < effPull) {
    return 1;
  }
  return stats.distinctVariants >= 2 ? 3 : 2;
}

/// Calculate integer level: `floor(sqrt(totalXP / 50)) + 1`.
int calculateLevel(int totalXP) {
  if (totalXP <= 0) return 1;
  final value = totalXP ~/ 50;
  return _integerSqrt(value) + 1;
}

int _integerSqrt(int n) {
  if (n <= 0) return 0;
  if (n < 4) return 1;
  var x0 = n ~/ 2;
  var x1 = (x0 + n ~/ x0) ~/ 2;
  while (x1 < x0) {
    x0 = x1;
    x1 = (x0 + n ~/ x0) ~/ 2;
  }
  return x0;
}

/// Map level to [Rank].
Rank rankForLevel(int level) {
  if (level < 5) return Rank.spark;
  if (level < 10) return Rank.ember;
  if (level < 15) return Rank.flame;
  if (level < 20) return Rank.blaze;
  if (level < 30) return Rank.comet;
  return Rank.star;
}

/// Summary of user progression up through [asOfDate].
final class ProgressionSummary {
  final int totalXP;
  final int level;
  final Rank rank;
  final int totalStars;
  final int trainedDays;
  final int totalPushReps;
  final int totalPullReps;

  const ProgressionSummary({
    required this.totalXP,
    required this.level,
    required this.rank,
    required this.totalStars,
    required this.trainedDays,
    this.totalPushReps = 0,
    this.totalPullReps = 0,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProgressionSummary &&
          totalXP == other.totalXP &&
          level == other.level &&
          rank == other.rank &&
          totalStars == other.totalStars &&
          trainedDays == other.trainedDays &&
          totalPushReps == other.totalPushReps &&
          totalPullReps == other.totalPullReps;

  @override
  int get hashCode => Object.hash(
        totalXP,
        level,
        rank,
        totalStars,
        trainedDays,
        totalPushReps,
        totalPullReps,
      );

  @override
  String toString() =>
      'ProgressionSummary(XP=$totalXP, level=$level, rank=$rank, stars=$totalStars, days=$trainedDays)';
}

/// Evaluates progression across canonical [logs] dated on or before [asOfDate].
/// Entries with `entry.key != entry.value.date` or `entry.key > asOfDate` are ignored.
ProgressionSummary evaluateProgression({
  required Map<CivilDate, DayLog> logs,
  required CivilDate asOfDate,
  Map<String, Exercise> catalogue = exerciseCatalogue,
}) {
  var totalXP = 0;
  var totalStars = 0;
  var trainedDays = 0;
  var totalPushReps = 0;
  var totalPullReps = 0;

  for (final entry in logs.entries) {
    final log = entry.value;
    if (entry.key != log.date || entry.key > asOfDate) continue;

    final stats = _computeDayStats(log.sets, catalogue);
    final goalXP = calculateGoalXP(
      goalPush: log.goalPush,
      goalPull: log.goalPull,
    );
    totalXP += math.min(stats.repXP, 2 * goalXP) + (stats.trained ? 20 : 0);
    totalPushReps += stats.pushReps;
    totalPullReps += stats.pullReps;

    if (stats.trained) {
      trainedDays++;
      final effPush = effectiveGoalPush(log.goalPush);
      final effPull = effectiveGoalPull(log.goalPull);
      if (stats.pushReps >= effPush && stats.pullReps >= effPull) {
        totalStars += stats.distinctVariants >= 2 ? 3 : 2;
      } else {
        totalStars += 1;
      }
    }
  }

  final level = calculateLevel(totalXP);
  final rank = rankForLevel(level);

  return ProgressionSummary(
    totalXP: totalXP,
    level: level,
    rank: rank,
    totalStars: totalStars,
    trainedDays: trainedDays,
    totalPushReps: totalPushReps,
    totalPullReps: totalPullReps,
  );
}
