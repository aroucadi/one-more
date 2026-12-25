import 'package:meta/meta.dart';

import 'calendar.dart';
import 'progression.dart';

/// The visual state of the trainee's streak flame.
enum FlameState { unlit, dimmed, lit }

/// The computed streak state including chain count, miss count, and flame state.
@immutable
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

/// Immutable effective-dated weekly rest-day rule (Spec §5.1, §7.5).
/// Enforces at most 3 ISO weekdays (1 = Monday .. 7 = Sunday).
@immutable
final class RestDayRule {
  RestDayRule({
    required this.effectiveFrom,
    required Set<int> weekdays,
  }) : weekdays = Set<int>.unmodifiable(weekdays) {
    if (effectiveFrom.weekday != DateTime.monday) {
      throw ArgumentError.value(
        effectiveFrom,
        'effectiveFrom',
        'RestDayRule effectiveFrom must be an ISO Monday (weekday == 1) per Spec §5.1.',
      );
    }
    if (this.weekdays.length > 3) {
      throw ArgumentError.value(
        weekdays,
        'weekdays',
        'At most 3 planned rest days per ISO week are permitted (Spec §5.1).',
      );
    }
    for (final day in this.weekdays) {
      if (day < DateTime.monday || day > DateTime.sunday) {
        throw ArgumentError.value(
          day,
          'weekdays',
          'Weekday must be ISO 1 (Mon) .. 7 (Sun).',
        );
      }
    }
  }

  final CivilDate effectiveFrom;
  final Set<int> weekdays;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RestDayRule &&
          runtimeType == other.runtimeType &&
          effectiveFrom == other.effectiveFrom &&
          weekdays.length == other.weekdays.length &&
          weekdays.containsAll(other.weekdays);

  @override
  int get hashCode =>
      Object.hash(effectiveFrom, Object.hashAllUnordered(weekdays));
}

/// Ordered effective-dated rest-day schedule (Spec §7.5).
@immutable
final class RestDayHistory {
  RestDayHistory(Iterable<RestDayRule> rules)
      : _rules = List<RestDayRule>.unmodifiable(
          rules.toList()
            ..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom)),
        ) {
    for (var i = 1; i < _rules.length; i++) {
      if (_rules[i].effectiveFrom == _rules[i - 1].effectiveFrom) {
        throw ArgumentError.value(
          _rules[i].effectiveFrom,
          'rules',
          'Duplicate RestDayRule effectiveFrom date.',
        );
      }
    }
  }

  static final RestDayHistory empty = RestDayHistory(const []);

  final List<RestDayRule> _rules;

  /// Counts planned rest days in the CLOSED interval [start, end] in O(rules).
  int countPlannedRestDaysClosed(CivilDate start, CivilDate end) {
    if (start.compareTo(end) > 0 || _rules.isEmpty) return 0;

    var count = 0;
    for (var i = 0; i < _rules.length; i++) {
      final rule = _rules[i];
      if (rule.weekdays.isEmpty) continue;

      final segStart =
          rule.effectiveFrom.compareTo(start) > 0 ? rule.effectiveFrom : start;
      final CivilDate segEnd;
      if (i + 1 < _rules.length) {
        final nextStart = _rules[i + 1].effectiveFrom;
        if (nextStart.compareTo(start) <= 0) continue;
        final prevDay = nextStart.addDays(-1);
        segEnd = prevDay.compareTo(end) < 0 ? prevDay : end;
      } else {
        segEnd = end;
      }

      if (segStart.compareTo(segEnd) > 0) continue;
      count += _countWeekdaysInClosedRange(segStart, segEnd, rule.weekdays);
    }
    return count;
  }

  static int _countWeekdaysInClosedRange(
    CivilDate start,
    CivilDate end,
    Set<int> weekdays,
  ) {
    final len = start.daysBetween(end) + 1;
    final fullWeeks = len ~/ 7;
    final rem = len % 7;
    final startWeekday = start.weekday;

    var total = fullWeeks * weekdays.length;
    if (rem > 0) {
      for (final w in weekdays) {
        if ((w - startWeekday + 7) % 7 < rem) {
          total++;
        }
      }
    }
    return total;
  }
}

/// Evaluates the Never Miss Twice streak automaton in O(k * r) where
/// k = number of trained days <= asOfDate and r = number of rest-day rules.
///
/// Accepts [logs] as [Iterable<DayLog>].
/// Throws [ArgumentError] if duplicate dates are detected or if both
/// [restDayHistory] and [plannedRestDays] are provided.
StreakState evaluateStreak({
  required Iterable<DayLog> logs,
  required CivilDate asOfDate,
  RestDayHistory? restDayHistory,
  Set<CivilDate>? plannedRestDays,
}) {
  if (restDayHistory != null && plannedRestDays != null) {
    throw ArgumentError(
      'Cannot provide both restDayHistory and plannedRestDays; use restDayHistory.',
    );
  }

  List<CivilDate>? sortedPlannedRestDays;
  if (plannedRestDays != null && plannedRestDays.isNotEmpty) {
    sortedPlannedRestDays = plannedRestDays.toList()..sort();
    final weekCounts = <int, int>{};
    for (final d in sortedPlannedRestDays) {
      final weekBucket = (d.dayIndex + 3) ~/ 7;
      final count = (weekCounts[weekBucket] ?? 0) + 1;
      if (count > 3) {
        throw ArgumentError.value(
          d,
          'plannedRestDays',
          'At most 3 planned rest days per ISO week are permitted (Spec §5.1). Week bucket $weekBucket has $count.',
        );
      }
      weekCounts[weekBucket] = count;
    }
  }

  final history = restDayHistory ?? RestDayHistory.empty;
  final seenDates = <CivilDate>{};
  final trainedDates = <CivilDate>[];

  for (final log in logs) {
    if (!seenDates.add(log.date)) {
      throw ArgumentError.value(
        log.date,
        'logs',
        'Duplicate DayLog date detected; merge day logs before evaluation.',
      );
    }
    if (log.date.compareTo(asOfDate) <= 0 && log.trained) {
      trainedDates.add(log.date);
    }
  }

  if (trainedDates.isEmpty) {
    return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
  }

  trainedDates.sort((a, b) => a.compareTo(b));

  int unplannedMissesBetween(CivilDate d1, CivilDate d2) {
    final gap = d1.daysBetween(d2) - 1;
    if (gap <= 0) return 0;
    final start = d1.addDays(1);
    final end = d2.addDays(-1);

    var restDays = 0;
    if (restDayHistory != null) {
      restDays = history.countPlannedRestDaysClosed(start, end);
    } else if (sortedPlannedRestDays != null && sortedPlannedRestDays.isNotEmpty) {
      restDays = _countSortedInRange(sortedPlannedRestDays, start, end);
    }
    final misses = gap - restDays;
    return misses < 0 ? 0 : misses;
  }

  var chain = 1;
  for (var i = 1; i < trainedDates.length; i++) {
    final misses = unplannedMissesBetween(trainedDates[i - 1], trainedDates[i]);
    if (misses >= 2) {
      chain = 1; // Prior chain extinguished; current trained day restarts at 1
    } else {
      chain += 1; // 0 or 1 unplanned miss: chain maintained
    }
  }

  final lastTrained = trainedDates.last;
  if (lastTrained == asOfDate) {
    return StreakState(chain: chain, miss: 0, flame: FlameState.lit);
  }

  // Today (asOfDate) is still active; count past intermediate days only
  final tailMisses = unplannedMissesBetween(lastTrained, asOfDate);
  if (tailMisses == 0) {
    return StreakState(chain: chain, miss: 0, flame: FlameState.lit);
  }
  if (tailMisses == 1) {
    return StreakState(chain: chain, miss: 1, flame: FlameState.dimmed);
  }
  return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
}

/// Evaluates the streak automaton from a map of [CivilDate] keys to [DayLog] values.
///
/// Validates that every map key exactly matches its corresponding [DayLog.date],
/// throwing [ArgumentError] on mismatch, before delegating to [evaluateStreak].
StreakState evaluateStreakFromMap({
  required Map<CivilDate, DayLog> logs,
  required CivilDate asOfDate,
  RestDayHistory? restDayHistory,
  Set<CivilDate>? plannedRestDays,
}) {
  for (final entry in logs.entries) {
    if (entry.key != entry.value.date) {
      throw ArgumentError(
        'Mismatched key ${entry.key} and DayLog.date ${entry.value.date}',
      );
    }
  }
  return evaluateStreak(
    logs: logs.values,
    asOfDate: asOfDate,
    restDayHistory: restDayHistory,
    plannedRestDays: plannedRestDays,
  );
}

/// Binary search helper to count elements in [sortedDates] in closed interval [start, end] in O(log n).
int _countSortedInRange(
  List<CivilDate> sortedDates,
  CivilDate start,
  CivilDate end,
) {
  var low = 0;
  var high = sortedDates.length;
  while (low < high) {
    final mid = (low + high) >> 1;
    if (sortedDates[mid].compareTo(start) < 0) {
      low = mid + 1;
    } else {
      high = mid;
    }
  }
  final startIndex = low;

  low = startIndex;
  high = sortedDates.length;
  while (low < high) {
    final mid = (low + high) >> 1;
    if (sortedDates[mid].compareTo(end) <= 0) {
      low = mid + 1;
    } else {
      high = mid;
    }
  }
  final endIndex = low;
  return endIndex - startIndex;
}
