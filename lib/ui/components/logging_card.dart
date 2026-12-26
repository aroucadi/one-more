import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/logging_card_notifier.dart';
import '../../state/undo_notifier.dart';
import '../theme/manga_theme.dart';

/// 3-Tap Logging Card with Variant Switcher, Quick Rep Chips,
/// "Do 1 Now" Limiter Break button, and 6-Second Undo banner.
class LoggingCard extends ConsumerWidget {
  const LoggingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(loggingCardProvider);
    final notifier = ref.read(loggingCardProvider.notifier);
    final undoState = ref.watch(undoProvider);
    final undoNotifier = ref.read(undoProvider.notifier);

    final isPush = state.selectedCategory == ExerciseCategory.push;
    final activeColor = isPush ? MangaTheme.pushAccent : MangaTheme.pullAccent;

    // Filter catalogue exercises for the active category
    final categoryExercises = exerciseCatalogue.values
        .where((e) => e.category == state.selectedCategory)
        .toList();

    final currentExercise = exerciseCatalogue[state.selectedExerciseId] ??
        categoryExercises.first;

    return Container(
      decoration: MangaTheme.comicCardDecoration,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Category Switcher (Push vs Pull)
          Row(
            children: [
              const Text(
                'LOG SET',
                style: TextStyle(
                  color: MangaTheme.inkWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              // Segmented Category Tabs
              Container(
                decoration: BoxDecoration(
                  color: MangaTheme.inkDark,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: MangaTheme.inkCardBorder, width: 1),
                ),
                child: Row(
                  children: [
                    _CategoryTab(
                      label: 'PUSH',
                      isSelected: isPush,
                      selectedColor: MangaTheme.pushAccent,
                      onTap: () => notifier.setCategory(ExerciseCategory.push),
                    ),
                    _CategoryTab(
                      label: 'PULL',
                      isSelected: !isPush,
                      selectedColor: MangaTheme.pullAccent,
                      onTap: () => notifier.setCategory(ExerciseCategory.pull),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Exercise Variant Selector (Horizontal scrollable chips)
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categoryExercises.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final ex = categoryExercises[index];
                final isSelected = ex.id == state.selectedExerciseId;
                return GestureDetector(
                  onTap: () => notifier.setExercise(ex.id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? activeColor.withAlpha(51)
                          : MangaTheme.inkDark,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isSelected ? activeColor : MangaTheme.inkCardBorder,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Text(
                      ex.name,
                      style: TextStyle(
                        color: isSelected ? activeColor : MangaTheme.inkMuted,
                        fontSize: 11,
                        fontWeight:
                            isSelected ? FontWeight.w900 : FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Rep Display & Stepper
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: MangaTheme.inkDark,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: MangaTheme.inkCardBorder, width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _StepperButton(
                  icon: Icons.remove_rounded,
                  onTap: () => notifier.adjustReps(-1),
                ),
                Column(
                  children: [
                    Text(
                      '${state.repCount}',
                      style: TextStyle(
                        color: activeColor,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      currentExercise.isIsometric ? 'SECONDS HOLD' : 'REPETITIONS',
                      style: const TextStyle(
                        color: MangaTheme.inkMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
                _StepperButton(
                  icon: Icons.add_rounded,
                  onTap: () => notifier.adjustReps(1),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Quick-Add Rep Chips
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _QuickChip(label: '-5', delta: -5, onTap: notifier.adjustReps),
              _QuickChip(label: '-1', delta: -1, onTap: notifier.adjustReps),
              _QuickChip(label: '+1', delta: 1, onTap: notifier.adjustReps),
              _QuickChip(label: '+5', delta: 5, onTap: notifier.adjustReps),
              _QuickChip(label: '+10', delta: 10, onTap: notifier.adjustReps),
            ],
          ),
          const SizedBox(height: 16),

          // Primary Actions: [LOG SET] and ["DO 1 NOW" Limiter Break]
          Row(
            children: [
              // Main Log Button
              Expanded(
                flex: 3,
                child: ElevatedButton(
                  onPressed: state.isSubmitting
                      ? null
                      : () => notifier.logCurrentReps(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: activeColor,
                    foregroundColor: MangaTheme.inkBlack,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    state.isSubmitting
                        ? 'LOGGING...'
                        : 'LOG ${state.repCount} REPS',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // "Do 1 Now" Limiter Break Button (Spec §7.2)
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: state.isSubmitting ? null : () => notifier.logOneNow(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: MangaTheme.flameGold,
                    side: const BorderSide(color: MangaTheme.flameGold, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bolt_rounded, size: 16, color: MangaTheme.flameGold),
                      SizedBox(width: 4),
                      Text(
                        'DO 1 NOW',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // 6-Second Undo Banner (Spec §7.3)
          if (undoState.canUndo) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: MangaTheme.flameDimmed.withAlpha(38),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: MangaTheme.flameDimmed, width: 1.5),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.history_rounded,
                    color: MangaTheme.flameDimmed,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Logged ${undoState.lastSet?.count}x (${undoState.secondsRemaining}s left)',
                      style: const TextStyle(
                        color: MangaTheme.inkWhite,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => undoNotifier.undo(),
                    style: TextButton.styleFrom(
                      foregroundColor: MangaTheme.flameGold,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: const Text(
                      'UNDO',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 16),
                    color: MangaTheme.inkMuted,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => undoNotifier.dismiss(),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color selectedColor;
  final VoidCallback onTap;

  const _CategoryTab({
    required this.label,
    required this.isSelected,
    required this.selectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? MangaTheme.inkBlack : MangaTheme.inkMuted,
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepperButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: MangaTheme.inkCard,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: MangaTheme.inkCardBorder, width: 1),
          ),
          child: Icon(icon, color: MangaTheme.inkWhite, size: 22),
        ),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  final int delta;
  final void Function(int delta) onTap;

  const _QuickChip({
    required this.label,
    required this.delta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(delta),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: MangaTheme.inkDark,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: MangaTheme.inkCardBorder, width: 1),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: MangaTheme.inkMuted,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
