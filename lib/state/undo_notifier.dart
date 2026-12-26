import 'dart:async';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../ports/training_store.dart';
import 'training_providers.dart';

/// State representing an active 6-second undo grace window.
class UndoState {
  final String? lastSetId;
  final WorkoutSet? lastSet;
  final int secondsRemaining;

  const UndoState({
    this.lastSetId,
    this.lastSet,
    this.secondsRemaining = 0,
  });

  bool get canUndo => lastSetId != null && secondsRemaining > 0;

  UndoState copyWith({
    String? lastSetId,
    WorkoutSet? lastSet,
    int? secondsRemaining,
    bool clear = false,
  }) {
    if (clear) {
      return const UndoState();
    }
    return UndoState(
      lastSetId: lastSetId ?? this.lastSetId,
      lastSet: lastSet ?? this.lastSet,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
    );
  }
}

/// Manages the 6-second undo grace window per Spec §7.3.
class UndoNotifier extends StateNotifier<UndoState> {
  final TrainingStore _store;
  Timer? _countdownTimer;

  UndoNotifier(this._store) : super(const UndoState());

  /// Activates the 6-second undo window when a new set is logged.
  void registerLoggedSet({required String setId, required WorkoutSet set}) {
    _countdownTimer?.cancel();
    state = UndoState(
      lastSetId: setId,
      lastSet: set,
      secondsRemaining: 6,
    );

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.secondsRemaining <= 1) {
        timer.cancel();
        state = const UndoState();
      } else {
        state = state.copyWith(secondsRemaining: state.secondsRemaining - 1);
      }
    });
  }

  /// Cancels and rolls back the logged set if still within the grace window.
  Future<bool> undo() async {
    final setId = state.lastSetId;
    if (setId == null || state.secondsRemaining <= 0) {
      return false;
    }

    _countdownTimer?.cancel();
    state = const UndoState();

    try {
      await _store.deleteSet(setId);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Manually dismisses the undo banner early (permanent commit).
  void dismiss() {
    _countdownTimer?.cancel();
    state = const UndoState();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }
}

final undoProvider = StateNotifierProvider<UndoNotifier, UndoState>((ref) {
  final store = ref.watch(trainingStoreProvider);
  return UndoNotifier(store);
});
