import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/settings/domain/user_profile_entity.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/extensions/num_ext.dart';
import '../common/widgets/widgets.dart';

/// "About you": birth date, sex, height, weight. Shared by onboarding and the profile editor.
class AboutYouFields extends ConsumerWidget {
  const AboutYouFields({super.key, required this.profile, required this.onChanged});
  final UserProfile profile;
  final ValueChanged<UserProfile> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(unitsProvider);
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldRow(
          label: 'Birth date',
          value: DateFmt.full(profile.birthDate),
          unit: '${profile.age} y',
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: profile.birthDate,
              initialEntryMode: DatePickerEntryMode.input,
              fieldHintText: 'dd/mm/yyyy',
              firstDate: DateTime(1920),
              lastDate: DateTime.now().subtract(const Duration(days: 365 * 12)),
            );
            if (d != null) onChanged(profile.copyWith(birthDate: d));
          },
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              Expanded(child: Text('Sex', style: AppText.body(c))),
              Seg<Sex>(
                values: Sex.values,
                selected: profile.sex,
                label: (s) => s == Sex.male ? 'Male' : 'Female',
                onChanged: (s) => onChanged(profile.copyWith(sex: s)),
              ),
            ],
          ),
        ),
        FieldRow(
          label: 'Height',
          value: u.fmtLength(profile.heightCm),
          unit: u.l,
          onTap: () async {
            final v = await promptNumber(context, title: 'Height', initial: u.lengthOut(profile.heightCm), unit: u.l);
            if (v != null && v > 0) onChanged(profile.copyWith(heightCm: u.lengthIn(v)));
          },
        ),
        FieldRow(
          label: 'Weight',
          value: u.fmtWeight(profile.weightKg),
          unit: u.w,
          onTap: () async {
            final v = await promptNumber(context, title: 'Weight', initial: u.weightOut(profile.weightKg), unit: u.w);
            if (v != null && v > 0) onChanged(profile.copyWith(weightKg: u.weightIn(v)));
          },
        ),
      ],
    );
  }
}

/// "Activity & goal": activity level, cut / maintain / bulk, target weight and rate.
class ActivityGoalFields extends ConsumerWidget {
  const ActivityGoalFields({super.key, required this.profile, required this.onChanged});
  final UserProfile profile;
  final ValueChanged<UserProfile> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(unitsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel('Day to day, without workouts'),
        RadioList<ActivityLevel>(
          values: ActivityLevel.values,
          selected: profile.activity,
          label: (a) => a.label,
          hint: (a) => a.hint,
          onChanged: (a) => onChanged(profile.copyWith(activity: a)),
        ),
        const SectionLabel('Goal'),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Seg<GoalType>(
            values: GoalType.values,
            selected: profile.goal,
            label: (g) => g.label,
            fontSize: 15,
            gap: 22,
            onChanged: (g) => onChanged(profile.copyWith(goal: g)),
          ),
        ),
        if (profile.goal != GoalType.maintain) ...[
          const SizedBox(height: 8),
          FieldRow(
            label: 'Target weight',
            value: profile.targetWeightKg == null ? '–' : u.fmtWeight(profile.targetWeightKg!),
            unit: u.w,
            muted: profile.targetWeightKg == null,
            onTap: () async {
              final v = await promptNumber(
                context,
                title: 'Target weight',
                initial: profile.targetWeightKg == null ? null : u.weightOut(profile.targetWeightKg!),
                unit: u.w,
              );
              if (v != null && v > 0) onChanged(profile.copyWith(targetWeightKg: u.weightIn(v)));
            },
          ),
          FieldRow(
            label: 'Rate',
            value: u.weightOut(profile.rateKgPerWeek).roundTo(0.05).trim,
            unit: '${u.w} / week',
            onTap: () async {
              final v = await promptNumber(
                context,
                title: 'Rate per week',
                initial: u.weightOut(profile.rateKgPerWeek),
                unit: '${u.w} / week',
              );
              if (v != null && v > 0 && v <= 2.5) onChanged(profile.copyWith(rateKgPerWeek: u.weightIn(v)));
            },
          ),
        ],
      ],
    );
  }
}

/// Thin progress bars of a multi-step flow (`.pg`).
class StepBars extends StatelessWidget {
  const StepBars({super.key, required this.count, required this.done, this.top = 0});
  final int count;
  final int done;
  final double top;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Row(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(child: Container(height: 2, color: i < done ? c.accent : c.line)),
          ],
        ],
      ),
    );
  }
}
