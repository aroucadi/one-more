import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/training_providers.dart';
import '../theme/manga_theme.dart';

/// Dual Concentric Rings widget displaying Push (Outer) and Pull (Inner) daily progress.
class ConcentricRings extends ConsumerWidget {
  const ConcentricRings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayLog = ref.watch(todayLogProvider);

    final pushDone = todayLog.totalPushReps;
    final pushGoal = todayLog.effectiveGoalPush;
    final pullDone = todayLog.totalPullReps;
    final pullGoal = todayLog.effectiveGoalPull;

    final pushFraction = pushGoal > 0 ? (pushDone / pushGoal).clamp(0.0, 1.0) : 0.0;
    final pullFraction = pullGoal > 0 ? (pullDone / pullGoal).clamp(0.0, 1.0) : 0.0;

    final bothGoalsMet = pushDone >= pushGoal && pullDone >= pullGoal && pushGoal > 0;

    return Container(
      decoration: MangaTheme.comicCardDecoration,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'DAILY MOVEMENT ENGINE',
                style: TextStyle(
                  color: MangaTheme.inkWhite,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              if (bothGoalsMet)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: MangaTheme.flameGold.withAlpha(51),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: MangaTheme.flameGold, width: 1),
                  ),
                  child: const Text(
                    'GOALS CLEARED!',
                    style: TextStyle(
                      color: MangaTheme.flameGold,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Rings and Center Display
          Row(
            children: [
              // Custom Rings Canvas
              SizedBox(
                width: 130,
                height: 130,
                child: CustomPaint(
                  painter: _DualRingsPainter(
                    pushProgress: pushFraction,
                    pullProgress: pullFraction,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${pushDone + pullDone}',
                          style: const TextStyle(
                            color: MangaTheme.inkWhite,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Text(
                          'TOTAL REPS',
                          style: TextStyle(
                            color: MangaTheme.inkMuted,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),

              // Progress Stats
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Push Row
                    _RingMetricRow(
                      label: 'PUSH (OUTER)',
                      color: MangaTheme.pushAccent,
                      current: pushDone,
                      goal: pushGoal,
                      fraction: pushFraction,
                    ),
                    const SizedBox(height: 14),

                    // Pull Row
                    _RingMetricRow(
                      label: 'PULL (INNER)',
                      color: MangaTheme.pullAccent,
                      current: pullDone,
                      goal: pullGoal,
                      fraction: pullFraction,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingMetricRow extends StatelessWidget {
  final String label;
  final Color color;
  final int current;
  final int goal;
  final double fraction;

  const _RingMetricRow({
    required this.label,
    required this.color,
    required this.current,
    required this.goal,
    required this.fraction,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
            Text(
              '$current / $goal',
              style: const TextStyle(
                color: MangaTheme.inkWhite,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: fraction,
            backgroundColor: color.withAlpha(38),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}

class _DualRingsPainter extends CustomPainter {
  final double pushProgress;
  final double pullProgress;

  _DualRingsPainter({
    required this.pushProgress,
    required this.pullProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 6;
    final innerRadius = outerRadius - 14;

    const strokeWidth = 9.0;

    // Track Paints
    final outerTrackPaint = Paint()
      ..color = MangaTheme.pushAccentMuted
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final innerTrackPaint = Paint()
      ..color = MangaTheme.pullAccentMuted
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    // Progress Paints
    final outerProgressPaint = Paint()
      ..color = MangaTheme.pushAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final innerProgressPaint = Paint()
      ..color = MangaTheme.pullAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Draw Tracks
    canvas.drawCircle(center, outerRadius, outerTrackPaint);
    canvas.drawCircle(center, innerRadius, innerTrackPaint);

    // Draw Outer Push Arc (starts at top -pi/2)
    if (pushProgress > 0) {
      final sweepAngle = 2 * pi * pushProgress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerRadius),
        -pi / 2,
        sweepAngle,
        false,
        outerProgressPaint,
      );
    }

    // Draw Inner Pull Arc (starts at top -pi/2)
    if (pullProgress > 0) {
      final sweepAngle = 2 * pi * pullProgress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: innerRadius),
        -pi / 2,
        sweepAngle,
        false,
        innerProgressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DualRingsPainter oldDelegate) {
    return oldDelegate.pushProgress != pushProgress ||
        oldDelegate.pullProgress != pullProgress;
  }
}
