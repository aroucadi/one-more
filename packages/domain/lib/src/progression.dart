import 'dart:math';
import 'package:meta/meta.dart';

import 'calendar.dart';
import 'catalogue.dart';

/// Maximum allowed daily goal repetitions to prevent numeric overflow.
const int maxDailyGoalReps = 10000;

/// Maximum allowed single-set or daily repetitions to prevent numeric overflow.
const int maxDailyReps = 10000;

/// Backwards-compatible alias for [maxDailyReps].
const int maxSetReps = maxDailyReps;

/// Rank tiers representing trainee progression.
enum Rank { spark, ember, flame, blaze, comet, star }

/// A logged set for a specific exercise and repetition count.
@immutable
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
}

/// Pure integer square root via Newton-Raphson iteration.
///
/// Guaranteed to match `floor(sqrt(n))` without IEEE-754 precision drift
/// across Dart VM, dart2wasm, and dart2js (Web).
int isqrt(int n) {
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

/// Calculates trainee level from total XP using the pure-integer formula:
/// `level = isqrt(totalXP ~/ 50) + 1`
int calculateLevel(int totalXP) {
  if (totalXP <= 0) return 1;
  return isqrt(totalXP ~/ 50) + 1;
}

/// Calculates trainee rank tier from [level].
///
/// Throws [RangeError] if [level] < 1.
Rank calculateRank(int level) {
  if (level < 1) {
    throw RangeError.range(level, 1, null, 'level', 'Level must be >= 1.');
  }
  if (level < 5) return Rank.spark;
  if (level < 10) return Rank.ember;
  if (level < 15) return Rank.flame;
  if (level < 20) return Rank.blaze;
  if (level < 30) return Rank.comet;
  return Rank.star;
}

/// Daily training log containing sets performed and daily goals.
@immutable
class DayLog {
  final CivilDate date;
  final List<WorkoutSet> sets;
  final int goalPush;
  final int goalPull;

  DayLog({
    required this.date,
    required List<WorkoutSet> sets,
    required this.goalPush,
    required this.goalPull,
  }) : sets = List<WorkoutSet>.unmodifiable(sets);

  /// Sanitized and clamped push goal: `goalPush.clamp(1, maxDailyGoalReps)`.
  int get effectiveGoalPush => goalPush.clamp(1, maxDailyGoalReps);

  /// Sanitized and clamped pull goal: `goalPull.clamp(0, maxDailyGoalReps)`.
  int get effectiveGoalPull => goalPull.clamp(0, maxDailyGoalReps);

  /// Total repetitions completed for push exercises (ignoring unknown IDs and clamped).
  int get totalPushReps {
    var total = 0;
    for (final s in sets) {
      if (s.count <= 0) continue;
      final clampedCount = min(s.count, maxDailyReps);
      final ex = exerciseCatalogue[s.exerciseId];
      if (ex != null && ex.category == ExerciseCategory.push) {
        total += clampedCount;
      }
    }
    return min(total, maxDailyReps);
  }

  /// Total repetitions completed for pull exercises (ignoring unknown IDs and clamped).
  int get totalPullReps {
    var total = 0;
    for (final s in sets) {
      if (s.count <= 0) continue;
      final clampedCount = min(s.count, maxDailyReps);
      final ex = exerciseCatalogue[s.exerciseId];
      if (ex != null && ex.category == ExerciseCategory.pull) {
        total += clampedCount;
      }
    }
    return min(total, maxDailyReps);
  }

  /// A day is trained if total valid reps > 0.
  bool get trained => totalPushReps + totalPullReps > 0;

  /// Set of distinct valid exercise IDs logged with count > 0 on this day.
  Set<String> get distinctExerciseIds {
    final result = <String>{};
    for (final s in sets) {
      if (s.count > 0 && exerciseCatalogue.containsKey(s.exerciseId)) {
        result.add(s.exerciseId);
      }
    }
    return Set<String>.unmodifiable(result);
  }

  /// Raw XP earned from repetitions:
  /// `repXP = sum(effectiveReps * catalogue[exerciseId].weight)`
  /// where daily push and pull repetitions are each clamped to [maxDailyReps]
  /// to prevent set-splitting daily ceiling bypass exploits.
  ///
  /// Sets are evaluated sequentially in chronological list order.
  /// When cumulative repetitions in an exercise category exceed [maxDailyReps],
  /// repetitions are truncated on a first-in basis.
  int get repXP {
    var remPush = maxDailyReps;
    var remPull = maxDailyReps;
    var total = 0;

    for (final s in sets) {
      if (s.count <= 0) continue;
      final ex = exerciseCatalogue[s.exerciseId];
      if (ex == null) continue;

      if (ex.category == ExerciseCategory.push) {
        if (remPush <= 0) continue;
        final count = min(min(s.count, maxDailyReps), remPush);
        remPush -= count;
        total += count * ex.weight;
      } else if (ex.category == ExerciseCategory.pull) {
        if (remPull <= 0) continue;
        final count = min(min(s.count, maxDailyReps), remPull);
        remPull -= count;
        total += count * ex.weight;
      }
    }
    return total;
  }

  /// Target goal XP:
  /// `goalXP = effectiveGoalPush * 2 + effectiveGoalPull * 4`
  int get goalXP => effectiveGoalPush * 2 + effectiveGoalPull * 4;

  /// Daily XP earned:
  /// - 0 if !trained
  /// - `min(repXP, 2 * goalXP) + 20` if trained
  int get dayXP => !trained ? 0 : min(repXP, 2 * goalXP) + 20;

  /// Stars earned for this day:
  /// - 0 stars: not trained
  /// - 1 star: trained (at least 1 valid rep completed)
  /// - 2 stars: reached daily goals (push >= goalPush AND pull >= goalPull)
  /// - 3 stars: reached goals AND logged at least 2 distinct exercise variants
  int get stars {
    if (!trained) return 0;

    final pushMet = totalPushReps >= effectiveGoalPush;
    final pullMet = effectiveGoalPull == 0 || totalPullReps >= effectiveGoalPull;

    if (pushMet && pullMet) {
      if (distinctExerciseIds.length >= 2) {
        return 3;
      }
      return 2;
    }

    return 1;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! DayLog || runtimeType != other.runtimeType) return false;
    if (date != other.date ||
        goalPush != other.goalPush ||
        goalPull != other.goalPull ||
        sets.length != other.sets.length) {
      return false;
    }
    for (var i = 0; i < sets.length; i++) {
      if (sets[i] != other.sets[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode =>
      Object.hash(date, goalPush, goalPull, Object.hashAll(sets));
}
