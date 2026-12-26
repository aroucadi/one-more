import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/training_providers.dart';
import '../theme/manga_theme.dart';

/// 6-Card Onboarding Flow introducing Ren and calibrated starting goals.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Calibrated user inputs
  int _pushGoal = 20;
  int _pullGoal = 5;
  final Set<int> _restDays = {3, 7}; // Wednesday (3) and Sunday (7)

  static const int _totalPages = 6;

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _finishOnboarding() {
    ref.read(userSettingsProvider.notifier).completeOnboarding(
          pushGoal: _pushGoal,
          pullGoal: _pullGoal,
          restDays: _restDays,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MangaTheme.inkDark,
      body: SafeArea(
        child: Column(
          children: [
            // Top Indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'ONE MORE // PROLOGUE',
                    style: TextStyle(
                      color: MangaTheme.inkMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                    ),
                  ),
                  Text(
                    '${_currentPage + 1} / $_totalPages',
                    style: const TextStyle(
                      color: MangaTheme.flameGold,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),

            // Page Content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: [
                  _buildCard1LimiterBreak(),
                  _buildCard2NeverMissTwice(),
                  _buildCard3ConcentricEngine(),
                  _buildCard4CalibrateGoals(),
                  _buildCard5RestDays(),
                  _buildCard6TheOath(),
                ],
              ),
            ),

            // Bottom Nav Controls
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: const Text(
                        'BACK',
                        style: TextStyle(
                          color: MangaTheme.inkMuted,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 60),

                  // Progress Dots
                  Row(
                    children: List.generate(_totalPages, (i) {
                      final isActive = i == _currentPage;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: isActive ? 20 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isActive
                              ? MangaTheme.flameLit
                              : MangaTheme.inkCardBorder,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),

                  // Next / Finish Button
                  ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MangaTheme.flameLit,
                      foregroundColor: MangaTheme.inkBlack,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      _currentPage == _totalPages - 1 ? 'BEGIN' : 'NEXT',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard1LimiterBreak() {
    return _MangaCardContainer(
      badge: 'ACT I',
      title: 'THE LIMITER BREAK',
      icon: Icons.bolt_rounded,
      accentColor: MangaTheme.flameGold,
      content:
          'Monumental 2-hour workout programs always fail. Life gets busy, friction wins, and your motivation burns out.\n\n'
          'Ren discovered the immutable law of strength:\n\n'
          '"A single repetition done today destroys zero repetitions planned for tomorrow."',
    );
  }

  Widget _buildCard2NeverMissTwice() {
    return _MangaCardContainer(
      badge: 'ACT II',
      title: 'NEVER MISS TWICE',
      icon: Icons.local_fire_department_rounded,
      accentColor: MangaTheme.flameLit,
      content:
          'Your discipline is visualized as a living habit flame.\n\n'
          '• TRAIN: Your flame blazes bright and your streak climbs.\n'
          '• MISS 1 DAY: Your flame dims to amber. Your streak remains alive.\n'
          '• MISS 2 CONSECUTIVE DAYS: The fire goes out. Never miss twice.',
    );
  }

  Widget _buildCard3ConcentricEngine() {
    return _MangaCardContainer(
      badge: 'ACT III',
      title: 'CONCENTRIC ENGINE',
      icon: Icons.sync_rounded,
      accentColor: MangaTheme.pullAccent,
      content:
          'Modern life hunches us forward. Push-ups build power, but without pulling, shoulders collapse.\n\n'
          'ONE MORE pairs Push with Pull in concentric rings:\n'
          'Push: Push-ups, Incline, Wall, Diamond.\n'
          'Pull: Dead hangs, Doorframe rows, Pull-ups.\n\n'
          'Balance your engine.',
    );
  }

  Widget _buildCard4CalibrateGoals() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: MangaTheme.comicCardDecoration,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: MangaTheme.pushAccent.withAlpha(38),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'ACT IV // CALIBRATION',
              style: TextStyle(
                color: MangaTheme.pushAccent,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'CALIBRATE STARTING GOALS',
            style: TextStyle(
              color: MangaTheme.inkWhite,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Choose your baseline daily volume. You can complete reps in micro-sets throughout your day.',
            style: TextStyle(color: MangaTheme.inkMuted, fontSize: 12),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Push Goal Stepper
          _GoalStepper(
            label: 'DAILY PUSH GOAL',
            color: MangaTheme.pushAccent,
            value: _pushGoal,
            onChanged: (val) => setState(() => _pushGoal = val.clamp(1, 200)),
          ),
          const SizedBox(height: 20),

          // Pull Goal Stepper
          _GoalStepper(
            label: 'DAILY PULL GOAL',
            color: MangaTheme.pullAccent,
            value: _pullGoal,
            onChanged: (val) => setState(() => _pullGoal = val.clamp(0, 100)),
          ),
        ],
      ),
    );
  }

  Widget _buildCard5RestDays() {
    const days = [
      MapEntry(1, 'M'),
      MapEntry(2, 'T'),
      MapEntry(3, 'W'),
      MapEntry(4, 'T'),
      MapEntry(5, 'F'),
      MapEntry(6, 'S'),
      MapEntry(7, 'S'),
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: MangaTheme.comicCardDecoration,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: MangaTheme.flameGold.withAlpha(38),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'ACT V // RECOVERY',
              style: TextStyle(
                color: MangaTheme.flameGold,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'PLANNED REST DAYS',
            style: TextStyle(
              color: MangaTheme.inkWhite,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Rest is essential armor. Planned rest days preserve your flame and never count as a miss.',
            style: TextStyle(color: MangaTheme.inkMuted, fontSize: 12),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),

          // Weekday selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: days.map((entry) {
              final isRest = _restDays.contains(entry.key);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isRest) {
                      _restDays.remove(entry.key);
                    } else {
                      _restDays.add(entry.key);
                    }
                  });
                },
                child: Container(
                  width: 38,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isRest
                        ? MangaTheme.flameGold.withAlpha(51)
                        : MangaTheme.inkDark,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isRest
                          ? MangaTheme.flameGold
                          : MangaTheme.inkCardBorder,
                      width: isRest ? 2.0 : 1.0,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    entry.value,
                    style: TextStyle(
                      color: isRest
                          ? MangaTheme.flameGold
                          : MangaTheme.inkMuted,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const Text(
            'Gold days = Planned Rest Days',
            style: TextStyle(color: MangaTheme.inkMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildCard6TheOath() {
    return _MangaCardContainer(
      badge: 'ACT VI',
      title: 'THE HUNTER\'S OATH',
      icon: Icons.shield_rounded,
      accentColor: MangaTheme.flameLit,
      content:
          'Every week, a colossal Titan of Inertia descends with 400 HP.\n\n'
          'Every day you hit your push and pull goals, you strike up to 100 damage against it.\n\n'
          'No excuses. No zero days. When fatigue whispers to quit, you do ONE MORE.',
    );
  }
}

class _MangaCardContainer extends StatelessWidget {
  final String badge;
  final String title;
  final IconData icon;
  final Color accentColor;
  final String content;

  const _MangaCardContainer({
    required this.badge,
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: MangaTheme.comicCardDecoration,
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: accentColor.withAlpha(38),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              badge,
              style: TextStyle(
                color: accentColor,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Icon(icon, color: accentColor, size: 52),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: MangaTheme.inkWhite,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Text(
            content,
            style: const TextStyle(
              color: MangaTheme.inkPaper,
              fontSize: 14,
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _GoalStepper extends StatelessWidget {
  final String label;
  final Color color;
  final int value;
  final ValueChanged<int> onChanged;

  const _GoalStepper({
    required this.label,
    required this.color,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: MangaTheme.inkDark,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: MangaTheme.inkCardBorder, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$value REPS',
                style: const TextStyle(
                  color: MangaTheme.inkWhite,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                onPressed: () => onChanged(value - 5),
                icon: const Icon(Icons.remove_circle_outline_rounded),
                color: MangaTheme.inkMuted,
              ),
              IconButton(
                onPressed: () => onChanged(value + 5),
                icon: const Icon(Icons.add_circle_outline_rounded),
                color: color,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
