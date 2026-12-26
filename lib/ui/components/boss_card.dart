import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/training_providers.dart';
import '../theme/manga_theme.dart';

/// Card showing the current Weekly Boss Monster HP, damage dealt, and defeat status.
class BossCard extends ConsumerWidget {
  const BossCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(weeklyMonsterProvider);

    final isFelled = status.isDefeated;
    final borderColor = isFelled ? MangaTheme.flameGold : MangaTheme.bossAccent;

    return Container(
      decoration: MangaTheme.comicHighlightDecoration(borderColor: borderColor),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Boss Name and Tag
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: borderColor.withAlpha(38),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderColor, width: 1.5),
                ),
                child: Icon(
                  isFelled ? Icons.emoji_events_rounded : Icons.shield_moon_rounded,
                  color: borderColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'WEEKLY TITAN ENCOUNTER',
                      style: TextStyle(
                        color: MangaTheme.inkMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      isFelled ? 'TITAN FELLED: GOLIATH OF INERTIA' : 'GOLIATH OF INERTIA',
                      style: TextStyle(
                        color: isFelled ? MangaTheme.flameGold : MangaTheme.inkWhite,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: borderColor.withAlpha(38),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: borderColor, width: 1),
                ),
                child: Text(
                  isFelled ? 'CLEARED' : 'ACTIVE',
                  style: TextStyle(
                    color: borderColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // HP Bar & Damage Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isFelled
                    ? 'TOTAL DAMAGE: ${status.currentDamage} / ${status.maxHp} HP'
                    : 'BOSS HEALTH: ${status.remainingHp} / ${status.maxHp} HP',
                style: const TextStyle(
                  color: MangaTheme.inkWhite,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${(status.damagePercentage * 100).toInt()}% DEFEATED',
                style: TextStyle(
                  color: borderColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Inked Health Bar
          Stack(
            children: [
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: MangaTheme.bossBarBackground,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: MangaTheme.inkCardBorder, width: 1),
                ),
              ),
              FractionallySizedBox(
                widthFactor: status.damagePercentage,
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: borderColor.withAlpha(128),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Flavor Text / Mechanics
          Text(
            isFelled
                ? 'Victory achieved! You have broken through inertia this week. Claim your honor.'
                : 'Completing daily goals deals up to 100 DMG per day. Slay before Sunday midnight!',
            style: const TextStyle(
              color: MangaTheme.inkMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
