import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/training_providers.dart';
import '../theme/manga_theme.dart';

/// Dynamic Habit Flame indicator component representing the
/// Never Miss Twice habit automaton state.
class FlameCounter extends ConsumerWidget {
  const FlameCounter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(streakStateProvider);

    final Color flameColor;
    final String statusLabel;
    final String subtitle;
    final IconData flameIcon;

    switch (streak.flame) {
      case FlameState.lit:
        flameColor = MangaTheme.flameLit;
        statusLabel = 'FLAME BLAZING';
        subtitle = streak.chain == 1
            ? 'First spark ignited! Keep the momentum.'
            : 'Unstoppable! Habit engine at full power.';
        flameIcon = Icons.local_fire_department_rounded;
        break;
      case FlameState.dimmed:
        flameColor = MangaTheme.flameDimmed;
        statusLabel = 'FLAME DIMMED';
        subtitle = 'Warning: 1 miss recorded. Train today to rekindle!';
        flameIcon = Icons.whatshot_outlined;
        break;
      case FlameState.unlit:
        flameColor = MangaTheme.flameUnlit;
        statusLabel = 'FLAME EXTINCT';
        subtitle = 'No active chain. Log 1 rep to strike a new spark!';
        flameIcon = Icons.brightness_low_rounded;
        break;
    }

    return Container(
      decoration: MangaTheme.comicHighlightDecoration(borderColor: flameColor),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          // Flame Icon with Comic Glow
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: flameColor.withAlpha(38),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: flameColor, width: 2),
            ),
            child: Icon(
              flameIcon,
              color: flameColor,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),

          // Streak Counter and Status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      '${streak.chain}',
                      style: TextStyle(
                        color: flameColor,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      streak.chain == 1 ? 'DAY STREAK' : 'DAYS STREAK',
                      style: const TextStyle(
                        color: MangaTheme.inkWhite,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: flameColor.withAlpha(51),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: flameColor, width: 1),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          color: flameColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: MangaTheme.inkMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
