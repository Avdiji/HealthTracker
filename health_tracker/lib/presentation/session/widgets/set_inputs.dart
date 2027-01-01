import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/exercises/domain/exercise_entity.dart';
import '../../../core/settings/state/settings_provider.dart';
import '../../../utils/extensions/num_ext.dart';
import '../../common/widgets/widgets.dart';

/// Steppers for one set, by tracking type. Shared by the logger and the log editor; weights are in kg.
class SetInputs extends ConsumerWidget {
  const SetInputs({
    super.key,
    required this.exercise,
    required this.weight,
    required this.reps,
    required this.durationSec,
    required this.distance,
    required this.onWeight,
    required this.onReps,
    required this.onDuration,
    required this.onDistance,
  });

  final Exercise exercise;
  final double weight;
  final int reps;
  final int durationSec;
  final double distance;
  final ValueChanged<double> onWeight;
  final ValueChanged<int> onReps;
  final ValueChanged<int> onDuration;
  final ValueChanged<double> onDistance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(unitsProvider);
    Future<void> edit(String title, double initial, String unit, bool dec, void Function(double) set) async {
      final v = await promptNumber(context, title: title, initial: initial, unit: unit, decimal: dec);
      if (v != null) set(v);
    }

    Widget repsStepper(double top) => StepperValue(
      top: top,
      value: '$reps',
      unit: l10n.repsUnit,
      onMinus: () => onReps(reps - 1),
      onPlus: () => onReps(reps + 1),
      onTapValue: () => edit(l10n.reps, reps.toDouble(), l10n.repsUnit, false, (v) => onReps(v.round())),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: switch (exercise.trackingType) {
        TrackingType.repsWeight => [
          StepperValue(
            top: 26,
            value: u.fmtWeight(weight),
            unit: u.w,
            onMinus: () => onWeight(weight - u.weightIn(u.weightStep)),
            onPlus: () => onWeight(weight + u.weightIn(u.weightStep)),
            onTapValue: () => edit(l10n.weight, u.weightOut(weight), u.w, true, (v) => onWeight(u.weightIn(v))),
          ),
          repsStepper(14),
        ],
        TrackingType.reps => [repsStepper(26)],
        TrackingType.time => [
          StepperValue(
            top: 26,
            value: formatDuration(durationSec),
            unit: l10n.minSec,
            onMinus: () => onDuration(durationSec - 15),
            onPlus: () => onDuration(durationSec + 15),
            onTapValue: () =>
                edit(l10n.seconds, durationSec.toDouble(), l10n.secUnit, false, (v) => onDuration(v.round())),
          ),
        ],
        TrackingType.distance => [
          StepperValue(
            top: 26,
            value: distance.trim,
            unit: exercise.unitLabel,
            onMinus: () => onDistance(distance - 0.5),
            onPlus: () => onDistance(distance + 0.5),
            onTapValue: () => edit(l10n.distance, distance, exercise.unitLabel, true, onDistance),
          ),
          StepperValue(
            top: 14,
            value: formatDuration(durationSec),
            unit: l10n.timeOptional,
            onMinus: () => onDuration(durationSec - 60),
            onPlus: () => onDuration(durationSec + 60),
            onTapValue: () => edit(l10n.minutes, durationSec / 60, 'min', true, (v) => onDuration((v * 60).round())),
          ),
        ],
      },
    );
  }
}
