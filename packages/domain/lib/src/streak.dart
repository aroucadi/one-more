import 'calendar.dart';
import 'progression.dart';

/// State of the trainee's habit flame.
enum FlameState { lit, dimmed, unlit }

/// Represents the state of a trainee's streak chain and miss status.
class StreakState {
  final int chain;
  final int miss;
  final FlameState flame;

  const StreakState({
    required this.chain,
    required this.miss,
    required this.flame,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StreakState &&
          runtimeType == other.runtimeType &&
          chain == other.chain &&
          miss == other.miss &&
          flame == other.flame;

  @override
  int get hashCode => Object.hash(chain, miss, flame);

  @override
  String toString() => 'StreakState(chain: $chain, miss: $miss, flame: $flame)';
}

/// Evaluates the Never Miss Twice streak automaton up to [asOfDate].
///
/// Invariants:
/// - Any logs dated strictly after [asOfDate] are ignored.
/// - If no trained days exist on or before [asOfDate], returns chain: 0, miss: 0, flame: unlit.
/// - STRICT INVARIANT: Does NOT use any unsound 'daysBetween >= 7' fast-forward shortcut.
///   Planned rest days can span multiple consecutive days across schedule shifts.
/// - Iterates civil day by day from the earliest trained day up to [asOfDate]:
///   1. Trained day (`logs[d]?.trained == true`): `chain = chain + 1`, `miss = 0`, `flame = FlameState.lit`.
///   2. Today (`d == asOfDate`) when not yet trained: preserve current `chain` and `miss`. Today is not yet a miss.
///   3. Planned rest day (`plannedRestDays.contains(d)` and not trained): identity transition (preserve `chain`, `miss`, `flame`).
///   4. Unplanned missed day (`miss == 0 && chain > 0`): `miss = 1`, `flame = FlameState.dimmed` (chain preserved).
///   5. Second consecutive miss or miss when chain is 0: `chain = 0`, `miss = 0`, `flame = FlameState.unlit`.
StreakState evaluateStreak({
  required Map<CivilDate, DayLog> logs,
  required Set<CivilDate> plannedRestDays,
  required CivilDate asOfDate,
}) {
  // Collect all trained dates on or before asOfDate in sorted order
  final trainedDates = <CivilDate>[];
  for (final entry in logs.entries) {
    final date = entry.key;
    if (date.compareTo(asOfDate) <= 0 && entry.value.trained) {
      trainedDates.add(date);
    }
  }

  if (trainedDates.isEmpty) {
    return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
  }

  trainedDates.sort();

  final startDate = trainedDates.first;
  final totalDays = startDate.daysBetween(asOfDate);

  var chain = 0;
  var miss = 0;
  var flame = FlameState.unlit;

  var current = startDate;

  for (var i = 0; i <= totalDays; i++) {
    final isTrained = logs[current]?.trained ?? false;
    final isToday = current == asOfDate;
    final isPlannedRest = plannedRestDays.contains(current);

    if (isTrained) {
      chain += 1;
      miss = 0;
      flame = FlameState.lit;
    } else if (isToday) {
      // Today not yet trained: does not count as a miss yet. Preserve current state.
    } else if (isPlannedRest) {
      // Planned rest day: preserve current state (identity transition).
    } else if (miss == 0 && chain > 0) {
      // First unplanned miss: dim flame, preserve chain.
      miss = 1;
      flame = FlameState.dimmed;
    } else {
      // Second consecutive miss, or miss when chain == 0: reset chain.
      chain = 0;
      miss = 0;
      flame = FlameState.unlit;
    }

    if (i < totalDays) {
      current = current.addDays(1);
    }
  }

  return StreakState(chain: chain, miss: miss, flame: flame);
}
