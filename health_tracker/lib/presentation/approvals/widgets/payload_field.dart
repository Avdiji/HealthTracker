import '../../../core/approvals/domain/proposal_payloads.dart';
import '../../../core/approvals/domain/record_type.dart';
import '../../../core/body/domain/body_entry_entity.dart';
import '../../../core/exercises/domain/exercise_entity.dart';
import '../../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../common/widgets/widgets.dart';

enum PayloadFieldKind {
  text,

  /// Text with several lines that may be empty.
  note,
  sessionName,
  muscles,
  choice,

  /// yyyy-MM-dd, HH:mm, or both in one ISO text.
  day,
  time,
  dateTime,
  grams,
  whole,
  energy,
  weight,
  length,
  duration,
  distance,

  /// Exercises of a workout with their targets, or of a logged one with all sets.
  targets,
  loggedExercises,
  sets,

  /// Another exercise from the library.
  swap,
}

/// One value of a proposal the user can change before approving it (F-AP-02).
final class PayloadField {
  const PayloadField(
    this.key,
    this.label,
    this.kind, {
    this.optional = false,
    this.values = const [],
    this.valueLabel,
    this.scalesMacros = false,
  });

  final String key;
  final String label;
  final PayloadFieldKind kind;

  /// Whether it may be left empty.
  final bool optional;

  /// What a [PayloadFieldKind.choice] offers.
  final List<String> values;
  final String Function(String)? valueLabel;

  /// Energy and macros follow when the amount changes.
  final bool scalesMacros;
}

/// The editable fields of everything the AI can propose. Keys are the ones of `ProposalPayloads`.
abstract final class PayloadSpecs {
  static const macroKeys = ['kcal', 'protein_g', 'carbs_g', 'fat_g'];

  static List<PayloadField> get _portion => [
    PayloadField('grams', l10n.grams, PayloadFieldKind.grams, optional: true, scalesMacros: true),
    PayloadField('kcal', l10n.energy, PayloadFieldKind.energy),
    PayloadField('protein_g', l10n.protein, PayloadFieldKind.grams),
    PayloadField('carbs_g', l10n.carbs, PayloadFieldKind.grams),
    PayloadField('fat_g', l10n.fat, PayloadFieldKind.grams),
  ];

  static PayloadField get _meal => PayloadField(
    'meal',
    l10n.fieldMeal,
    PayloadFieldKind.choice,
    values: ProposalPayloads.meals,
    valueLabel: (v) => Meal.values.byName(v).label,
  );

  static List<PayloadField> get dish => [
    PayloadField('name', l10n.name, PayloadFieldKind.text),
    ..._portion,
    PayloadField('ingredients', l10n.fieldNote, PayloadFieldKind.note),
  ];

  /// When a meal was eaten; the meal itself has its own tabs.
  static List<PayloadField> get mealTime => [
    PayloadField('day', l10n.day, PayloadFieldKind.day),
    PayloadField('time', l10n.fieldTime, PayloadFieldKind.time),
  ];

  static List<PayloadField> get exercise => [
    PayloadField('name', l10n.name, PayloadFieldKind.text),
    _trackedAs,
    ..._details,
  ];

  static PayloadField get _trackedAs => PayloadField(
    'tracking_type',
    l10n.trackedAs,
    PayloadFieldKind.choice,
    values: ProposalPayloads.trackingTypes,
    valueLabel: (v) => TrackingType.values.byName(v).label,
  );

  static List<PayloadField> get _details => [
    PayloadField(
      'category',
      l10n.category,
      PayloadFieldKind.choice,
      values: ProposalPayloads.categories,
      valueLabel: (v) => ExerciseCategory.values.byName(v).label,
    ),
    PayloadField('muscle_groups', l10n.muscleGroups, PayloadFieldKind.muscles),
    PayloadField('equipment', l10n.equipment, PayloadFieldKind.note),
    PayloadField('notes', l10n.notes, PayloadFieldKind.note),
  ];

  static List<PayloadField> get workout => [
    PayloadField('name', l10n.name, PayloadFieldKind.text),
    PayloadField('notes', l10n.notes, PayloadFieldKind.note),
    PayloadField('exercises', l10n.exercises, PayloadFieldKind.targets),
  ];

  static List<PayloadField> get session => [
    PayloadField('name', l10n.name, PayloadFieldKind.sessionName),
    PayloadField('started_at', l10n.day, PayloadFieldKind.dateTime),
    PayloadField('kcal_burned', l10n.burned, PayloadFieldKind.energy, optional: true),
    PayloadField('notes', l10n.notes, PayloadFieldKind.note),
    PayloadField('exercises', l10n.exercises, PayloadFieldKind.loggedExercises),
  ];

  static List<PayloadField> get _measures => [
    PayloadField('weight_kg', l10n.weight, PayloadFieldKind.weight, optional: true),
    for (final m in Measure.values.skip(1))
      PayloadField('${m.name}_cm', m.label, PayloadFieldKind.length, optional: true),
    PayloadField('note', l10n.fieldNote, PayloadFieldKind.note),
  ];

  static List<PayloadField> get body => [PayloadField('date', l10n.day, PayloadFieldKind.day), ..._measures];

  /// One exercise inside a workout. What it is can only be changed while it isn't in the library yet: changing a
  /// workout must not change the exercise everywhere else.
  static List<PayloadField> target(TrackingType type, {required bool isNew}) => [
    if (isNew) PayloadField('name', l10n.name, PayloadFieldKind.text),
    PayloadField('name', l10n.swapExercise, PayloadFieldKind.swap),
    PayloadField('sets', l10n.metricSets, PayloadFieldKind.whole),
    ...switch (type) {
      TrackingType.repsWeight => [
        PayloadField('reps', l10n.reps, PayloadFieldKind.whole, optional: true),
        PayloadField('weight_kg', l10n.weight, PayloadFieldKind.weight, optional: true),
      ],
      TrackingType.reps => [PayloadField('reps', l10n.reps, PayloadFieldKind.whole, optional: true)],
      TrackingType.time => [PayloadField('duration_sec', l10n.fieldTime, PayloadFieldKind.duration, optional: true)],
      TrackingType.distance => [PayloadField('distance', l10n.distance, PayloadFieldKind.distance, optional: true)],
    },
    if (isNew) ...[_trackedAs, ..._details],
  ];

  static List<PayloadField> logged({required bool isNew}) => [
    if (isNew) PayloadField('name', l10n.name, PayloadFieldKind.text),
    PayloadField('name', l10n.swapExercise, PayloadFieldKind.swap),
    PayloadField('sets', l10n.metricSets, PayloadFieldKind.sets),
    if (isNew) ...[_trackedAs, ..._details],
  ];

  /// What can be changed on an existing record, the same as `ProposalPayloads.recordFields` accepts.
  static List<PayloadField> record(RecordType type) => switch (type) {
    RecordType.foodEntry => [
      PayloadField('name', l10n.name, PayloadFieldKind.text),
      PayloadField('day', l10n.day, PayloadFieldKind.day),
      PayloadField('time', l10n.fieldTime, PayloadFieldKind.time),
      _meal,
      ..._portion,
      PayloadField('note', l10n.fieldNote, PayloadFieldKind.note),
    ],
    RecordType.exercise => [PayloadField('name', l10n.name, PayloadFieldKind.text), ..._details],
    RecordType.workout => workout,
    RecordType.session => session,
    RecordType.bodyEntry => _measures,
  };
}
