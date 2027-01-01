import '../core/approvals/domain/proposal_entity.dart';
import '../core/assistant/domain/data_access_policy_entity.dart';
import '../core/body/domain/body_entry_entity.dart';
import '../core/exercises/domain/exercise_entity.dart';
import '../core/nutrition/domain/food_log_entry_entity.dart';
import '../core/progress/domain/progress_point_entity.dart';
import '../core/progress/domain/training_week_entity.dart';
import '../core/schedule/domain/workout_plan_entity.dart';
import '../core/sessions/domain/session_entity.dart';
import '../core/sessions/domain/set_log_entity.dart';
import '../core/settings/domain/app_language.dart';
import '../core/settings/domain/user_profile_entity.dart';
import '../core/workouts/domain/workout_exercise_entity.dart';
import '../utils/extensions/num_ext.dart';
import '../utils/formatters/units.dart';
import 'date_fmt.dart';
import 'l10n.dart';

/// Names of the domain's enums and entities in the current language.

extension UnitsLabel on Units {
  /// Units of weight, energy and length.
  String get w => weight.label;
  String get e => energy.label;
  String get l => length.label;

  /// "78.4 kg"
  String weightWithUnit(double kg) => l10n.valueWithUnit(fmtWeight(kg), w);

  /// "2,350 kcal"
  String energyWithUnit(double kcal) => l10n.valueWithUnit(fmtEnergy(kcal), e);
}

extension WeightUnitLabel on WeightUnit {
  String get label => switch (this) {
    WeightUnit.kg => l10n.unitKg,
    WeightUnit.lb => l10n.unitLb,
  };
}

extension EnergyUnitLabel on EnergyUnit {
  String get label => switch (this) {
    EnergyUnit.kcal => l10n.unitKcal,
    EnergyUnit.kj => l10n.unitKj,
  };
}

extension LengthUnitLabel on LengthUnit {
  String get label => switch (this) {
    LengthUnit.cm => l10n.unitCm,
    LengthUnit.inch => l10n.unitIn,
  };
}

extension AppLanguageLabel on AppLanguage {
  /// In the language itself, so everybody finds their own.
  String get nativeName => L10n.nameOf(this);
}

/// Name of a logged workout: the stored default name is shown in the current language.
String sessionName(String stored) => stored == Session.defaultName ? l10n.workout : stored;

extension SessionLabel on Session {
  String get displayName => sessionName(isSingleExercise ? byExercise.single.first.exerciseName : name);
}

extension MealLabel on Meal {
  String get label => switch (this) {
    Meal.breakfast => l10n.mealBreakfast,
    Meal.lunch => l10n.mealLunch,
    Meal.dinner => l10n.mealDinner,
    Meal.snack => l10n.mealSnack,
  };

  /// Short form for the tabs.
  String get tab => l10n.mealTabs(name);
}

extension FoodLogEntryLabel on FoodLogEntry {
  /// "1.5 servings" / "120 g"; empty when unknown.
  String get amountLabel {
    if (servings != null) {
      // French uses the singular below 2: "1,5 portion".
      final one = L10n.language == AppLanguage.fr ? servings! < 2 : servings == 1;
      return l10n.servingsCount(one ? 1 : 2, servings!.trim);
    }
    if (grams != null) return l10n.gramsValue('${grams!.round()}');
    return '';
  }
}

extension ActivityLevelLabel on ActivityLevel {
  String get label => switch (this) {
    ActivityLevel.sedentary => l10n.activitySedentary,
    ActivityLevel.moderate => l10n.activityModerate,
    ActivityLevel.very => l10n.activityVery,
  };

  String get hint => switch (this) {
    ActivityLevel.sedentary => l10n.activitySedentaryHint,
    ActivityLevel.moderate => l10n.activityModerateHint,
    ActivityLevel.very => l10n.activityVeryHint,
  };
}

extension GoalTypeLabel on GoalType {
  String get label => switch (this) {
    GoalType.cut => l10n.goalCut,
    GoalType.maintain => l10n.goalMaintain,
    GoalType.bulk => l10n.goalBulk,
  };
}

extension MeasureLabel on Measure {
  String get label => switch (this) {
    Measure.weight => l10n.weight,
    Measure.waist => l10n.measureWaist,
    Measure.chest => l10n.measureChest,
    Measure.arm => l10n.measureArm,
    Measure.hips => l10n.measureHips,
  };
}

extension TrackingTypeLabel on TrackingType {
  String get label => switch (this) {
    TrackingType.repsWeight => l10n.trackRepsWeight,
    TrackingType.reps => l10n.repsUnit,
    TrackingType.time => l10n.trackTime,
    TrackingType.distance => l10n.trackDistance,
  };
}

extension ExerciseCategoryLabel on ExerciseCategory {
  String get label => switch (this) {
    ExerciseCategory.legs => l10n.catLegs,
    ExerciseCategory.push => l10n.catPush,
    ExerciseCategory.pull => l10n.catPull,
    ExerciseCategory.core => l10n.catCore,
    ExerciseCategory.cardio => l10n.catCardio,
    ExerciseCategory.other => l10n.catOther,
  };
}

extension ExerciseLabel on Exercise {
  /// "Quads, glutes · barbell"; the tracking type when neither is set.
  String get shortSubtitle => _parts.isEmpty ? trackingType.label : _parts.join(' · ');

  /// "Quads, glutes · barbell · reps × kg"
  String get subtitle => [..._parts, trackingType.label].join(' · ');

  /// The stored unit, readable.
  String get unitLabel => switch (unit) {
    Exercise.kg => l10n.unitKg,
    Exercise.km => l10n.unitKm,
    _ => unit,
  };

  List<String> get _parts => [
    if (muscleGroups.isNotEmpty) _cap(muscleGroups.join(', ')),
    if (equipment.isNotEmpty) equipment,
  ];

  static String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

extension WorkoutExerciseLabel on WorkoutExercise {
  /// "4 × 5 · 105 kg"
  String summary(Units u) {
    final parts = <String>[];
    switch (exercise.trackingType) {
      case TrackingType.repsWeight:
      case TrackingType.reps:
        parts.add('$targetSets × ${targetReps ?? '–'}');
        if (targetWeight != null && exercise.trackingType == TrackingType.repsWeight) {
          parts.add(l10n.valueWithUnit(u.weightOut(targetWeight!).trim, u.w));
        }
      case TrackingType.time:
        parts.add('$targetSets × ${targetDurationSec == null ? '–' : formatDuration(targetDurationSec!)}');
      case TrackingType.distance:
        parts.add('$targetSets × ${l10n.valueWithUnit(targetDistance?.trim ?? '–', exercise.unitLabel)}');
    }
    return parts.join(' · ');
  }
}

extension OrderSlotLabel on OrderSlot {
  /// A workout that is just being created may have no name yet.
  String get label => isRest ? l10n.restDay : (name.isEmpty ? l10n.newWorkout : name);
}

/// "Mon, Thu" / "Every 3 days" / "In order" / "Off"
String planSummary(WorkoutPlan? p) => switch (p) {
  null => l10n.off,
  WeekdaysPlan(:final sorted) =>
    sorted.length == 7 ? l10n.everyDays(1) : sorted.map((d) => DateFmt.weekdays[d - 1]).join(', '),
  IntervalPlan(:final every) => l10n.everyDays(every),
  WorkoutOrder() => l10n.planInOrder,
};

/// "Push → Pull → Rest day"
String orderLine(WorkoutOrder o) => o.slots.map((s) => s.label).join(' → ');

extension SetLogLabel on SetLog {
  /// "107.5 kg × 5" / "9 reps" / "1:30" / "2 km". Weight passes through [w] for unit conversion.
  String label({String Function(double kg)? w, String? unit, String? distanceUnit}) => switch (trackingType) {
    TrackingType.repsWeight =>
      '${l10n.valueWithUnit(w?.call(weight ?? 0) ?? (weight ?? 0).trim, unit ?? l10n.unitKg)} × ${reps ?? 0}',
    TrackingType.reps => l10n.repsValue('${reps ?? 0}'),
    TrackingType.time => formatDuration(durationSec ?? 0),
    TrackingType.distance => l10n.valueWithUnit((distance ?? 0).trim, distanceUnit ?? l10n.unitKm),
  };
}

extension ProgressMetricLabel on ProgressMetric {
  String get label => switch (this) {
    ProgressMetric.max => l10n.metricMax,
    ProgressMetric.volume => l10n.metricVolume,
    ProgressMetric.reps => l10n.reps,
  };
}

extension ProgressRangeLabel on ProgressRange {
  String get label => switch (this) {
    ProgressRange.w1 => l10n.range1w,
    ProgressRange.m1 => l10n.range1m,
    ProgressRange.m3 => l10n.range3m,
    ProgressRange.y1 => l10n.range1y,
    ProgressRange.all => l10n.all,
  };
}

extension TrainingMetricLabel on TrainingMetric {
  String get label => switch (this) {
    TrainingMetric.sets => l10n.metricSets,
    TrainingMetric.volume => l10n.metricVolume,
    TrainingMetric.energy => l10n.burned,
  };
}

extension DataCategoryLabel on DataCategory {
  /// `label` is the English name the AI gets to see.
  String get title => switch (this) {
    DataCategory.profile => l10n.categoryProfile,
    DataCategory.training => l10n.categoryTraining,
    DataCategory.nutrition => l10n.categoryNutrition,
    DataCategory.body => l10n.categoryBody,
    DataCategory.progress => l10n.progress,
  };
}

extension ProposalKindLabel on ProposalKind {
  String get label => switch (this) {
    ProposalKind.mealLog => l10n.kindMeal,
    ProposalKind.exercises => l10n.kindExercises,
    ProposalKind.workout => l10n.kindWorkout,
    ProposalKind.workoutPlan => l10n.plan,
    ProposalKind.sessionLog => l10n.kindWorkoutLog,
    ProposalKind.bodyEntry => l10n.kindBody,
    ProposalKind.intakeTargets => l10n.kindTargets,
    ProposalKind.edit => l10n.kindEdit,
    ProposalKind.delete => l10n.kindDelete,
  };
}

/// "P 14 · C 68 · F 12"
String macroLine(double protein, double carbs, [double? fat]) => [
  l10n.macroProtein('${protein.round()}'),
  l10n.macroCarbs('${carbs.round()}'),
  if (fat != null) l10n.macroFat('${fat.round()}'),
].join(' · ');
