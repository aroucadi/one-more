/// ONE MORE pure Dart domain core and progression engine.
library;

export 'src/calendar.dart' show CivilDate;
export 'src/catalogue.dart'
    show Exercise, ExerciseCategory, ExerciseVariant, exerciseCatalogue;
export 'src/monsters.dart' show WeeklyMonster, calculateDayDamage, isDefeated;
export 'src/progression.dart'
    show
        DayLog,
        Rank,
        WorkoutSet,
        calculateLevel,
        calculateRank,
        isqrt,
        maxDailyGoalReps,
        maxDailyRepXP,
        maxSetReps;
export 'src/streak.dart' show FlameState, StreakState, evaluateStreak;
