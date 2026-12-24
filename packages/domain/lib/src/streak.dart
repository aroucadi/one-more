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
/// - Iterates day by day from the earliest trained day up to [asOfDate].
/// - If an empty gap between consecutive active days is >= 14 calendar days, the chain
///   is guaranteed to have reset to 0 (because at most 3 planned rest days can exist in any
///   7-day period, meaning >= 14 days contains at least 8 non-rest days without training,
///   exceeding the 2-miss reset threshold), allowing O(1) fast-forwarding to avoid iteration DoS.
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

  // Find the relevant starting window: if there is any gap of >= 14 days between
  // consecutive trained dates, any chain prior to that gap was completely extinguished.
  var startIndex = 0;
  for (var i = 1; i < trainedDates.length; i++) {
    if (trainedDates[i - 1].daysBetween(trainedDates[i]) >= 14) {
      startIndex = i;
    }
  }

  // Also check if the gap from the last trained date to asOfDate is >= 14 days.
  final lastTrained = trainedDates.last;
  if (lastTrained.daysBetween(asOfDate) >= 14) {
    return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
  }

  var chain = 0;
  var miss = 0;
  var flame = FlameState.unlit;

  var current = trainedDates[startIndex];
  final totalDays = current.daysBetween(asOfDate);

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
      // Planned rest day: preserve current state.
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
