import 'dart:math' as math;

import 'calendar.dart';
import 'monsters.dart';

/// Exercise movement category.
enum ExerciseCategory { push, pull }

/// User progression rank derived from level.
enum Rank { spark, ember, flame, blaze, comet, star }

/// Definition of an exercise variant.
class Exercise {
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
          runtimeType == other.runtimeType &&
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
class WorkoutSet {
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
          runtimeType == other.runtimeType &&
          exerciseId == other.exerciseId &&
          count == other.count;

  @override
  int get hashCode => Object.hash(exerciseId, count);

  @override
  String toString() => 'WorkoutSet($exerciseId, $count)';
}

/// Complete canonical 23-exercise catalogue across Push and Pull.
const Map<String, Exercise> exerciseCatalogue = {
  // Push variants (12)
  // W=1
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
  // W=2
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
  // W=3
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
  // W=4
  'push_archer': Exercise(
    id: 'push_archer',
    name: 'Archer Push-up',
    category: ExerciseCategory.push,
    weight: 4,
  ),
  // W=5
  'push_one_arm': Exercise(
    id: 'push_one_arm',
    name: 'One-Arm Push-up',
    category: ExerciseCategory.push,
    weight: 5,
  ),

  // Pull variants (11)
  // W=1
  'pull_hang': Exercise(
    id: 'pull_hang',
    name: 'Dead Hang (reps/sec)',
    category: ExerciseCategory.pull,
    weight: 1,
  ),
  // W=2
  'pull_towel_hang': Exercise(
    id: 'pull_towel_hang',
    name: 'Towel Hang',
    category: ExerciseCategory.pull,
    weight: 2,
  ),
  'pull_row': Exercise(
    id: 'pull_row',
    name: 'Inverted Row',
    category: ExerciseCategory.pull,
    weight: 2,
  ),
  'pull_band': Exercise(
    id: 'pull_band',
    name: 'Band Pull-down',
    category: ExerciseCategory.pull,
    weight: 2,
  ),
  // W=3
  'pull_negative': Exercise(
    id: 'pull_negative',
    name: 'Negative Pull-up',
    category: ExerciseCategory.pull,
    weight: 3,
  ),
  // W=4
  'pull_over': Exercise(
    id: 'pull_over',
    name: 'Overhand Pull-up',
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
  // W=5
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
};

/// Daily workout log containing sets and targets.
class DayLog {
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

  /// Total Push repetitions across all sets.
  int get totalPushReps => totalPushRepsWith(exerciseCatalogue);

  /// Total Pull repetitions across all sets.
  int get totalPullReps => totalPullRepsWith(exerciseCatalogue);

  /// Whether the user trained today: totalPushReps + totalPullReps > 0.
  bool get trained => (totalPushReps + totalPullReps) > 0;

  /// Rep XP earned from all logged sets.
  int get repXP => calculateRepXP(sets, catalogue: exerciseCatalogue);

  /// Base Goal XP for the day's targets.
  int get goalXP => calculateGoalXP(goalPush: goalPush, goalPull: goalPull);

  /// Total XP awarded for the day (capped at 2 * goalXP + 20 training bonus).
  int get dayXP => calculateDayXP(this, catalogue: exerciseCatalogue);

  /// Stars earned for the day (0, 1, 2, or 3).
  int get stars => evaluateStars(this, catalogue: exerciseCatalogue);

  /// Daily damage dealt towards the weekly monster.
  int get dayDamage => calculateDayDamage(
        pushReps: totalPushReps,
        pullReps: totalPullReps,
        goalPush: goalPush,
        goalPull: goalPull,
      );

  int totalPushRepsWith(Map<String, Exercise> catalogue) {
    var total = 0;
    for (final s in sets) {
      if (s.count <= 0) continue;
      final ex = catalogue[s.exerciseId];
      if (ex != null && ex.category == ExerciseCategory.push) {
        total += s.count;
      }
    }
    return total;
  }

  int totalPullRepsWith(Map<String, Exercise> catalogue) {
    var total = 0;
    for (final s in sets) {
      if (s.count <= 0) continue;
      final ex = catalogue[s.exerciseId];
      if (ex != null && ex.category == ExerciseCategory.pull) {
        total += s.count;
      }
    }
    return total;
  }

  bool trainedWith(Map<String, Exercise> catalogue) =>
      (totalPushRepsWith(catalogue) + totalPullRepsWith(catalogue)) > 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DayLog &&
          runtimeType == other.runtimeType &&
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

/// Calculate Rep XP: sum(set.count * catalogue[set.exerciseId].weight).
int calculateRepXP(
  List<WorkoutSet> sets, {
  Map<String, Exercise> catalogue = exerciseCatalogue,
}) {
  var xp = 0;
  for (final s in sets) {
    if (s.count <= 0) continue;
    final ex = catalogue[s.exerciseId];
    if (ex != null) {
      xp += s.count * ex.weight;
    }
  }
  return xp;
}

/// Calculate Goal XP: goalPush * 2 + goalPull * 4.
int calculateGoalXP({required int goalPush, required int goalPull}) {
  final safePush = math.max(0, goalPush);
  final safePull = math.max(0, goalPull);
  return safePush * 2 + safePull * 4;
}

/// Calculate Day XP: min(repXP, 2 * goalXP) + (trained ? 20 : 0).
int calculateDayXP(
  DayLog log, {
  Map<String, Exercise> catalogue = exerciseCatalogue,
}) {
  final repXP = calculateRepXP(log.sets, catalogue: catalogue);
  final goalXP = calculateGoalXP(
    goalPush: log.goalPush,
    goalPull: log.goalPull,
  );
  final trained = log.trainedWith(catalogue);
  final capped = math.min(repXP, 2 * goalXP);
  return capped + (trained ? 20 : 0);
}

/// Evaluate stars earned for the day (0, 1, 2, or 3).
int evaluateStars(
  DayLog log, {
  Map<String, Exercise> catalogue = exerciseCatalogue,
}) {
  final trained = log.trainedWith(catalogue);
  if (!trained) return 0;

  final pushReps = log.totalPushRepsWith(catalogue);
  final pullReps = log.totalPullRepsWith(catalogue);

  // A goal of 0 or negative is always met.
  final pushGoalMet = pushReps >= log.goalPush;
  final pullGoalMet = pullReps >= log.goalPull;
  final twoStars = pushGoalMet && pullGoalMet;

  if (!twoStars) return 1;

  // 3 stars: 2 stars achieved AND logged >= 2 distinct exercise IDs with count > 0.
  final distinctExercises = <String>{};
  for (final s in log.sets) {
    if (s.count > 0 && catalogue.containsKey(s.exerciseId)) {
      distinctExercises.add(s.exerciseId);
    }
  }

  if (distinctExercises.length >= 2) {
    return 3;
  }
  return 2;
}

/// Calculate integer level: (sqrt(totalXP / 50)).floor() + 1.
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

/// Map level to Rank enum:
/// Level 1-4: spark
/// Level 5-9: ember
/// Level 10-14: flame
/// Level 15-19: blaze
/// Level 20-29: comet
/// Level 30+: star
Rank rankForLevel(int level) {
  if (level < 5) return Rank.spark;
  if (level < 10) return Rank.ember;
  if (level < 15) return Rank.flame;
  if (level < 20) return Rank.blaze;
  if (level < 30) return Rank.comet;
  return Rank.star;
}

/// Summary of user progression up through a given [asOfDate].
class ProgressionSummary {
  final int totalXP;
  final int level;
  final Rank rank;
  final int totalStars;
  final int trainedDays;

  const ProgressionSummary({
    required this.totalXP,
    required this.level,
    required this.rank,
    required this.totalStars,
    required this.trainedDays,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProgressionSummary &&
          runtimeType == other.runtimeType &&
          totalXP == other.totalXP &&
          level == other.level &&
          rank == other.rank &&
          totalStars == other.totalStars &&
          trainedDays == other.trainedDays;

  @override
  int get hashCode =>
      Object.hash(totalXP, level, rank, totalStars, trainedDays);

  @override
  String toString() =>
      'ProgressionSummary(XP=$totalXP, level=$level, rank=$rank, stars=$totalStars, days=$trainedDays)';
}

/// Evaluates progression across all [logs] dated on or before [asOfDate].
/// Logs dated strictly after [asOfDate] are ignored.
ProgressionSummary evaluateProgression({
  required Map<CivilDate, DayLog> logs,
  required CivilDate asOfDate,
  Map<String, Exercise> catalogue = exerciseCatalogue,
}) {
  var totalXP = 0;
  var totalStars = 0;
  var trainedDays = 0;

  for (final entry in logs.entries) {
    if (entry.key.compareTo(asOfDate) > 0) continue;
    final log = entry.value;
    if (log.date.compareTo(asOfDate) > 0) continue;

    totalXP += calculateDayXP(log, catalogue: catalogue);
    totalStars += evaluateStars(log, catalogue: catalogue);
    if (log.trainedWith(catalogue)) {
      trainedDays++;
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
  );
}
