import 'dart:math';
import 'package:meta/meta.dart';

/// Category of exercise movement.
enum ExerciseCategory { push, pull }

/// An exercise variant in the ONE MORE catalogue.
@immutable
class ExerciseVariant {
  final String id;
  final String name;
  final ExerciseCategory category;
  final int weight;
  final int? secondsPerRep;

  const ExerciseVariant({
    required this.id,
    required this.name,
    required this.category,
    required this.weight,
    this.secondsPerRep,
  })  : assert(weight > 0, 'Weight must be strictly positive (> 0)'),
        assert(secondsPerRep == null || secondsPerRep > 0,
            'secondsPerRep must be strictly positive (> 0)');

  /// Returns true if this variant is timed/isometric (e.g. dead hang, towel hang).
  bool get isIsometric => secondsPerRep != null;

  /// Converts hold duration in [seconds] to repetitions.
  ///
  /// Invariants:
  /// - Throws [StateError] if this exercise is not isometric.
  /// - Non-positive seconds (<= 0) yield 0 reps.
  /// - Two-Minute Rule: Any attempt >= 1 second yields at least 1 rep.
  /// - Reps are clamped to a maximum of 10,000.
  int repsFromHoldSeconds(int seconds) {
    if (!isIsometric) {
      throw StateError('Variant $id is not an isometric hold exercise.');
    }
    if (seconds <= 0) return 0;
    final spr = secondsPerRep!;
    if (spr <= 0) {
      throw StateError('secondsPerRep must be strictly positive (> 0), got $spr');
    }
    final rawReps = seconds ~/ spr;
    final effectiveReps = max(1, rawReps);
    return min(10000, effectiveReps);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExerciseVariant &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          category == other.category &&
          weight == other.weight &&
          secondsPerRep == other.secondsPerRep;

  @override
  int get hashCode => Object.hash(id, name, category, weight, secondsPerRep);
}

/// Backwards-compatible type alias for [ExerciseVariant].
typedef Exercise = ExerciseVariant;

/// The complete authoritative catalogue of all 28 exercise variants from Spec §6.
///
/// Contains:
/// - 12 Push variants (weights in 1..5)
/// - 16 Pull variants (weights in 1..8)
const Map<String, ExerciseVariant> exerciseCatalogue = {
  // Push variants (12)
  'push_wall': ExerciseVariant(
    id: 'push_wall',
    name: 'Wall Push-up',
    category: ExerciseCategory.push,
    weight: 1,
  ),
  'push_knee': ExerciseVariant(
    id: 'push_knee',
    name: 'Knee Push-up',
    category: ExerciseCategory.push,
    weight: 1,
  ),
  'push_incline': ExerciseVariant(
    id: 'push_incline',
    name: 'Incline Push-up',
    category: ExerciseCategory.push,
    weight: 1,
  ),
  'push_std': ExerciseVariant(
    id: 'push_std',
    name: 'Standard Push-up',
    category: ExerciseCategory.push,
    weight: 2,
  ),
  'push_wide': ExerciseVariant(
    id: 'push_wide',
    name: 'Wide Push-up',
    category: ExerciseCategory.push,
    weight: 2,
  ),
  'push_close': ExerciseVariant(
    id: 'push_close',
    name: 'Close Push-up',
    category: ExerciseCategory.push,
    weight: 2,
  ),
  'push_diamond': ExerciseVariant(
    id: 'push_diamond',
    name: 'Diamond Push-up',
    category: ExerciseCategory.push,
    weight: 3,
  ),
  'push_decline': ExerciseVariant(
    id: 'push_decline',
    name: 'Decline Push-up',
    category: ExerciseCategory.push,
    weight: 3,
  ),
  'push_pike': ExerciseVariant(
    id: 'push_pike',
    name: 'Pike Push-up',
    category: ExerciseCategory.push,
    weight: 3,
  ),
  'push_clap': ExerciseVariant(
    id: 'push_clap',
    name: 'Clap Push-up',
    category: ExerciseCategory.push,
    weight: 3,
  ),
  'push_archer': ExerciseVariant(
    id: 'push_archer',
    name: 'Archer Push-up',
    category: ExerciseCategory.push,
    weight: 4,
  ),
  'push_one_arm': ExerciseVariant(
    id: 'push_one_arm',
    name: 'One-Arm Push-up',
    category: ExerciseCategory.push,
    weight: 5,
  ),

  // Pull variants (16)
  'pull_hang': ExerciseVariant(
    id: 'pull_hang',
    name: 'Dead Hang (3 s = 1 rep)',
    category: ExerciseCategory.pull,
    weight: 1,
    secondsPerRep: 3,
  ),
  'pull_towel_hang': ExerciseVariant(
    id: 'pull_towel_hang',
    name: 'Towel Hang (2 s = 1 rep)',
    category: ExerciseCategory.pull,
    weight: 2,
    secondsPerRep: 2,
  ),
  'pull_row': ExerciseVariant(
    id: 'pull_row',
    name: 'Australian Row',
    category: ExerciseCategory.pull,
    weight: 2,
  ),
  'pull_band': ExerciseVariant(
    id: 'pull_band',
    name: 'Band Assisted',
    category: ExerciseCategory.pull,
    weight: 2,
  ),
  'pull_negative': ExerciseVariant(
    id: 'pull_negative',
    name: 'Negative',
    category: ExerciseCategory.pull,
    weight: 3,
  ),
  'pull_over': ExerciseVariant(
    id: 'pull_over',
    name: 'Pull-up',
    category: ExerciseCategory.pull,
    weight: 4,
  ),
  'pull_under': ExerciseVariant(
    id: 'pull_under',
    name: 'Chin-up',
    category: ExerciseCategory.pull,
    weight: 4,
  ),
  'pull_neutral': ExerciseVariant(
    id: 'pull_neutral',
    name: 'Neutral Grip',
    category: ExerciseCategory.pull,
    weight: 4,
  ),
  'pull_close': ExerciseVariant(
    id: 'pull_close',
    name: 'Close Grip',
    category: ExerciseCategory.pull,
    weight: 4,
  ),
  'pull_wide': ExerciseVariant(
    id: 'pull_wide',
    name: 'Wide Grip',
    category: ExerciseCategory.pull,
    weight: 5,
  ),
  'pull_commando': ExerciseVariant(
    id: 'pull_commando',
    name: 'Commando',
    category: ExerciseCategory.pull,
    weight: 5,
  ),
  'pull_towel': ExerciseVariant(
    id: 'pull_towel',
    name: 'Towel Pull-up',
    category: ExerciseCategory.pull,
    weight: 5,
  ),
  'pull_chest': ExerciseVariant(
    id: 'pull_chest',
    name: 'Chest to Bar',
    category: ExerciseCategory.pull,
    weight: 6,
  ),
  'pull_lsit': ExerciseVariant(
    id: 'pull_lsit',
    name: 'L-Sit Pull-up',
    category: ExerciseCategory.pull,
    weight: 6,
  ),
  'pull_archer': ExerciseVariant(
    id: 'pull_archer',
    name: 'Archer Pull-up',
    category: ExerciseCategory.pull,
    weight: 7,
  ),
  'pull_muscle_up': ExerciseVariant(
    id: 'pull_muscle_up',
    name: 'Muscle-up',
    category: ExerciseCategory.pull,
    weight: 8,
  ),
};
