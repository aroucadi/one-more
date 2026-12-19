import 'dart:math';

import 'calendar.dart';

/// Category of exercise movement.
enum ExerciseCategory { push, pull }

/// Rank tiers representing trainee progression.
enum Rank { spark, ember, flame, blaze, comet, star }

/// An exercise variant in the ONE MORE catalogue.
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
}

/// A logged set for a specific exercise and repetition count.
class WorkoutSet {
  final String exerciseId;
  final int count;

  const WorkoutSet({
    required this.exerciseId,
    required this.count,
  });
}

/// The complete static catalogue of all 22 exercise variants.
const Map<String, Exercise> exerciseCatalogue = {
  // Push variants (12)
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

  // Pull variants (10)
  'pull_hang': Exercise(
    id: 'pull_hang',
    name: 'Dead Hang (reps/sec)',
    category: ExerciseCategory.pull,
    weight: 1,
  ),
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
  'pull_negative': Exercise(
    id: 'pull_negative',
    name: 'Negative Pull-up',
    category: ExerciseCategory.pull,
    weight: 3,
  ),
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

/// Calculates trainee level from total XP using the canonical formula:
/// `level = floor(sqrt(totalXP / 50)) + 1`
int calculateLevel(int totalXP) {
  if (totalXP <= 0) return 1;
  return sqrt(totalXP / 50).floor() + 1;
}

/// Calculates trainee rank tier from [level].
Rank calculateRank(int level) {
  if (level < 5) return Rank.spark;
  if (level < 10) return Rank.ember;
  if (level < 15) return Rank.flame;
  if (level < 20) return Rank.blaze;
  if (level < 30) return Rank.comet;
  return Rank.star;
}

/// Daily training log containing sets performed and daily goals.
class DayLog {
  final CivilDate date;
  final List<WorkoutSet> sets;
  final int goalPush;
  final int goalPull;

  const DayLog({
    required this.date,
    required this.sets,
    required this.goalPush,
    required this.goalPull,
  });

  /// Total repetitions completed for push exercises (ignoring unknown IDs).
  int get totalPushReps {
    var total = 0;
    for (final s in sets) {
      if (s.count <= 0) continue;
      final ex = exerciseCatalogue[s.exerciseId];
      if (ex != null && ex.category == ExerciseCategory.push) {
        total += s.count;
      }
    }
    return total;
  }

  /// Total repetitions completed for pull exercises (ignoring unknown IDs).
  int get totalPullReps {
    var total = 0;
    for (final s in sets) {
      if (s.count <= 0) continue;
      final ex = exerciseCatalogue[s.exerciseId];
      if (ex != null && ex.category == ExerciseCategory.pull) {
        total += s.count;
      }
    }
    return total;
  }

  /// A day is trained if total reps > 0.
  bool get trained => totalPushReps + totalPullReps > 0;

  /// Set of distinct valid exercise IDs logged with count > 0 on this day.
  Set<String> get distinctExerciseIds {
    final result = <String>{};
    for (final s in sets) {
      if (s.count > 0 && exerciseCatalogue.containsKey(s.exerciseId)) {
        result.add(s.exerciseId);
      }
    }
    return result;
  }

  /// Raw XP earned from repetitions:
  /// `repXP = sum(count * catalogue[exerciseId].weight)`
  int get repXP {
    var total = 0;
    for (final s in sets) {
      if (s.count <= 0) continue;
      final ex = exerciseCatalogue[s.exerciseId];
      if (ex != null) {
        total += s.count * ex.weight;
      }
    }
    return total;
  }

  /// Target goal XP:
  /// `goalXP = goalPush * 2 + goalPull * 4`
  int get goalXP => goalPush * 2 + goalPull * 4;

  /// Daily XP earned, capped at 2 * goalXP, plus 20 bonus XP if trained:
  /// `dayXP = min(repXP, 2 * goalXP) + (trained ? 20 : 0)`
  int get dayXP => min(repXP, 2 * goalXP) + (trained ? 20 : 0);

  /// Stars earned for this day:
  /// - 0 stars: not trained
  /// - 1 star: trained
  /// - 2 stars: trained AND both goals met (`totalPushReps >= goalPush && totalPullReps >= goalPull`)
  ///   (A goal of 0 is always met)
  /// - 3 stars: 2 stars achieved AND user logged at least 2 distinct exercise IDs
  int get stars {
    if (!trained) return 0;
    final pushGoalMet = totalPushReps >= goalPush;
    final pullGoalMet = totalPullReps >= goalPull;
    if (!pushGoalMet || !pullGoalMet) {
      return 1;
    }
    if (distinctExerciseIds.length >= 2) {
      return 3;
    }
    return 2;
  }
}
