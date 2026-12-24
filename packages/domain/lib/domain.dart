/// ONE MORE pure Dart domain core and progression engine.
library;

export 'src/calendar.dart' show CivilDate, mondayOf;
export 'src/catalogue.dart'
    show Exercise, ExerciseCategory, ExerciseVariant, exerciseCatalogue;
export 'src/monsters.dart' show WeeklyMonster, calculateDayDamage;
export 'src/progression.dart'
    show
        DayLog,
        Rank,
        WorkoutSet,
        calculateLevel,
        calculateRank,
        isqrt,
        maxDailyGoalReps,
        maxDailyReps,
        maxSetReps;
export 'src/streak.dart'
    show
        FlameState,
        RestDayHistory,
        RestDayRule,
        StreakState,
        evaluateStreak,
        evaluateStreakFromMap;
