import 'calendar.dart';
import 'progression.dart';

/// Visual flame state of the streak.
enum FlameState { lit, dimmed, unlit }

/// Evaluated streak automaton state as of a given civil date.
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
  String toString() => 'StreakState(chain=$chain, miss=$miss, flame=$flame)';
}

/// Evaluates the "Never Miss Twice" streak automaton day-by-day up to [asOfDate].
/// Any logs dated strictly after [asOfDate] are ignored.
StreakState evaluateStreak({
  required Map<CivilDate, DayLog> logs,
  Set<CivilDate> plannedRestDays = const {},
  required CivilDate asOfDate,
}) {
  // Find earliest date <= asOfDate where logs[date]?.trained == true.
  CivilDate? startDate;
  for (final entry in logs.entries) {
    final d = entry.key;
    if (d > asOfDate || entry.value.date > asOfDate) continue;
    if (entry.value.trained) {
      if (startDate == null || d < startDate) {
        startDate = d;
      }
    }
  }

  if (startDate == null) {
    return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
  }

  var chain = 0;
  var miss = 0;
  var flame = FlameState.unlit;

  final totalDays = startDate.daysBetween(asOfDate);
  for (var i = 0; i <= totalDays; i++) {
    final d = startDate.addDays(i);
    final log = logs[d];
    final isTrained = log != null && log.date <= asOfDate && log.trained;

    if (isTrained) {
      // 1. Trained day
      chain = chain + 1;
      miss = 0;
      flame = FlameState.lit;
    } else if (d == asOfDate) {
      // 2. Today when not yet trained: preserve current chain, miss, and flame.
    } else if (plannedRestDays.contains(d)) {
      // 3. Planned rest day when not trained: preserve current chain, miss, and flame.
    } else if (miss == 0 && chain > 0) {
      // 4. Unplanned missed day: dim flame, preserve chain.
      miss = 1;
      flame = FlameState.dimmed;
    } else {
      // 5. Subsequent miss or miss when chain is 0: reset.
      chain = 0;
      miss = 0;
      flame = FlameState.unlit;
    }
  }

  return StreakState(chain: chain, miss: miss, flame: flame);
}
