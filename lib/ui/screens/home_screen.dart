import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/training_providers.dart';
import '../components/boss_card.dart';
import '../components/concentric_rings.dart';
import '../components/flame_counter.dart';
import '../components/logging_card.dart';
import '../theme/manga_theme.dart';

/// Main Dashboard Screen of ONE MORE.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progression = ref.watch(progressionProvider);
    final todayLog = ref.watch(todayLogProvider);

    final rankName = progression.rank.name.toUpperCase();

    return Scaffold(
      backgroundColor: MangaTheme.inkDark,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: MangaTheme.flameLit,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'ONE',
                style: TextStyle(
                  color: MangaTheme.inkBlack,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Text(
              'MORE',
              style: TextStyle(
                color: MangaTheme.inkWhite,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.0,
              ),
            ),
          ],
        ),
        actions: [
          // Level & Rank Chip
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: MangaTheme.inkCard,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: MangaTheme.flameGold, width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.military_tech_rounded,
                    color: MangaTheme.flameGold, size: 16),
                const SizedBox(width: 4),
                Text(
                  'LV.${progression.level} $rankName',
                  style: const TextStyle(
                    color: MangaTheme.flameGold,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Habit Flame Counter (Never Miss Twice)
              const FlameCounter(),
              const SizedBox(height: 14),

              // 2. Movement Engine Rings (Push / Pull)
              const ConcentricRings(),
              const SizedBox(height: 14),

              // 3. Weekly Boss Titan HP Card
              const BossCard(),
              const SizedBox(height: 14),

              // 4. 3-Tap Logging Card with Limiter Break & Undo
              const LoggingCard(),
              const SizedBox(height: 16),

              // 5. Today's Logged Sets List
              if (todayLog.sets.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 8),
                  child: Text(
                    'TODAY\'S LOGGED SETS',
                    style: TextStyle(
                      color: MangaTheme.inkMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: todayLog.sets.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    // Show most recent sets first
                    final set = todayLog.sets[todayLog.sets.length - 1 - index];
                    final exercise = exerciseCatalogue[set.exerciseId];
                    final isPush = exercise?.category == ExerciseCategory.push;
                    final accent = isPush
                        ? MangaTheme.pushAccent
                        : MangaTheme.pullAccent;

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: MangaTheme.inkCard,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: MangaTheme.inkCardBorder,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              exercise?.name ?? set.exerciseId,
                              style: const TextStyle(
                                color: MangaTheme.inkWhite,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            '+${set.count} reps',
                            style: TextStyle(
                              color: accent,
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
