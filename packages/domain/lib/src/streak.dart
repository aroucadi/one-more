import 'calendar.dart';
import 'progression.dart';

/// Visual flame state of the streak.
enum FlameState { lit, dimmed, unlit }

/// Evaluated streak automaton state as of a given civil date.
final class StreakState {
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
          chain == other.chain &&
          miss == other.miss &&
          flame == other.flame;

  @override
  int get hashCode => Object.hash(chain, miss, flame);

  @override
  String toString() => 'StreakState(chain=$chain, miss=$miss, flame=$flame)';
}

/// Effective-dated rest-day schedule per Spec §5.1 (max 3 ISO weekdays/week)
/// and §7.5 (updating rest days does not rewrite past weeks).
final class RestDaySchedule {
  final CivilDate effectiveFrom;
  final Set<int> weekdays;

  RestDaySchedule({
    required this.effectiveFrom,
    required Iterable<int> weekdays,
  }) : weekdays = Set.unmodifiable(
          (weekdays.where((w) => w >= 1 && w <= 7).toList()..sort()).take(3),
        );
}

/// Counts planned rest days strictly inside `(from, to)` across an ordered
/// history of [schedules] in O(|S| + 1) mathematical week arithmetic.
int _countScheduledRestStrictlyBetween(
  CivilDate from,
  CivilDate to,
  List<RestDaySchedule> sortedSchedules,
) {
  if (sortedSchedules.isEmpty || to.dayIndex - from.dayIndex <= 1) return 0;
  var total = 0;
  final rangeStart = from.addDays(1);
  final rangeEnd = to.addDays(-1);

  for (var i = 0; i < sortedSchedules.length; i++) {
    final sched = sortedSchedules[i];
    if (sched.weekdays.isEmpty) continue;

    final segStart =
        sched.effectiveFrom > rangeStart ? sched.effectiveFrom : rangeStart;
    final segEnd = (i + 1 < sortedSchedules.length)
        ? _minDate(rangeEnd, sortedSchedules[i + 1].effectiveFrom.addDays(-1))
        : rangeEnd;

    if (segStart > segEnd) continue;

    final spanDays = segStart.daysBetween(segEnd) + 1;
    final fullWeeks = spanDays ~/ 7;
    final remDays = spanDays % 7;

    total += fullWeeks * sched.weekdays.length;
    final startWeekday = segStart.weekday;
    for (var d = 0; d < remDays; d++) {
      final wd = ((startWeekday - 1 + d) % 7) + 1;
      if (sched.weekdays.contains(wd)) total++;
    }
  }
  return total;
}

CivilDate _minDate(CivilDate a, CivilDate b) => a <= b ? a : b;

/// Evaluates the "Never Miss Twice" streak automaton up to [asOfDate] in
/// O(|D| log |D| + |R| log |R|) time, immune to unbounded calendar-span DoS.
StreakState evaluateStreak({
  required Map<CivilDate, DayLog> logs,
  Set<CivilDate> plannedRestDays = const {},
  List<RestDaySchedule> restSchedules = const [],
  required CivilDate asOfDate,
  Map<String, Exercise> catalogue = exerciseCatalogue,
}) {
  final trainedDates = <CivilDate>[];
  for (final entry in logs.entries) {
    final d = entry.key;
    final log = entry.value;
    if (d != log.date || d > asOfDate) continue;
    if (log.trainedWith(catalogue)) {
      trainedDates.add(d);
    }
  }

  if (trainedDates.isEmpty) {
    return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
  }

  trainedDates.sort((a, b) => a.compareTo(b));
  final startDate = trainedDates.first;

  // Deduplicate schedule start dates (latest definition for same effectiveFrom wins).
  final scheduleByStart = <CivilDate, RestDaySchedule>{};
  for (final s in restSchedules) {
    scheduleByStart[s.effectiveFrom] = s;
  }
  final sortedSchedules = scheduleByStart.values.toList()
    ..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));

  bool isScheduledRest(CivilDate d) {
    RestDaySchedule? active;
    for (final s in sortedSchedules) {
      if (s.effectiveFrom <= d) {
        active = s;
      } else {
        break;
      }
    }
    return active != null && active.weekdays.contains(d.weekday);
  }

  // Keep only explicit rest dates not already covered by restSchedules to avoid double-counting.
  final explicitRestDays = <CivilDate>[
    for (final r in plannedRestDays)
      if (r > startDate && r < asOfDate && !isScheduledRest(r)) r,
  ]..sort((a, b) => a.compareTo(b));

  var restIdx = 0;

  int countRestStrictlyBetween(CivilDate from, CivilDate to) {
    while (restIdx < explicitRestDays.length && explicitRestDays[restIdx] <= from) {
      restIdx++;
    }
    var explicitCount = 0;
    while (restIdx < explicitRestDays.length && explicitRestDays[restIdx] < to) {
      explicitCount++;
      restIdx++;
    }
    return explicitCount +
        _countScheduledRestStrictlyBetween(from, to, sortedSchedules);
  }

  var chain = 1;
  for (var i = 1; i < trainedDates.length; i++) {
    final prev = trainedDates[i - 1];
    final curr = trainedDates[i];
    final interiorDays = prev.daysBetween(curr) - 1;
    final restCount = countRestStrictlyBetween(prev, curr);
    final missedDays = interiorDays - restCount;

    if (missedDays <= 1) {
      chain += 1;
    } else {
      chain = 1;
    }
  }

  final lastTrained = trainedDates.last;
  if (lastTrained == asOfDate) {
    return StreakState(chain: chain, miss: 0, flame: FlameState.lit);
  }

  final trailingInteriorDays = lastTrained.daysBetween(asOfDate) - 1;
  final trailingRestCount = countRestStrictlyBetween(lastTrained, asOfDate);
  final trailingMissedDays = trailingInteriorDays - trailingRestCount;

  if (trailingMissedDays <= 0) {
    return StreakState(chain: chain, miss: 0, flame: FlameState.lit);
  }
  if (trailingMissedDays == 1) {
    return StreakState(chain: chain, miss: 1, flame: FlameState.dimmed);
  }
  return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
}
