import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/assistant/domain/ai_task_entity.dart';
import '../../core/nutrition/domain/nutrition_goal_entity.dart';
import '../../core/nutrition/state/nutrition_goal_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/extensions/num_ext.dart';
import '../common/widgets/assistant_widgets.dart';
import '../common/widgets/widgets.dart';

/// Daily kcal / protein / carbs targets with the Mifflin-St Jeor suggestion (F-NU-03 / F-NU-09).
class TargetsScreen extends ConsumerStatefulWidget {
  const TargetsScreen({super.key});

  @override
  ConsumerState<TargetsScreen> createState() => _TargetsScreenState();
}

class _TargetsScreenState extends ConsumerState<TargetsScreen> {
  NutritionGoal? _g;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final saved = ref.watch(nutritionGoalProvider).value;
    final s = ref.watch(targetSuggestionProvider);
    final g = _g ?? saved ?? s?.goal ?? const NutritionGoal(kcal: 2000, protein: 120);
    void set(NutritionGoal x) => setState(() => _g = x);
    return CalmScaffold(
      scroll: true,
      top: const TopRow(left: BackLink('Me')),
      bottom: PillButton(
        'Save targets',
        onPressed: _g == null
            ? null
            : () async {
                await ref.read(saveGoalProvider)(_g!);
                if (context.mounted) Navigator.pop(context);
              },
      ),
      children: [
        const ScreenTitle('Daily targets'),
        GestureDetector(
          onTap: () async {
            final v = await promptNumber(
              context,
              title: 'Daily ${u.e}',
              initial: u.energyOut(g.kcal),
              unit: u.e,
              decimal: false,
            );
            if (v != null && v > 0) set(NutritionGoal(kcal: u.energyIn(v), protein: g.protein, carbs: g.carbs));
          },
          child: HeroNumber(u.fmtEnergy(g.kcal), unit: u.e, top: 26),
        ),
        HeroLabel(['per day'], right: [if (s != null) 'suggested ${u.fmtEnergy(s.goal.kcal)}']),
        StepperValue(
          top: 26,
          value: '${g.protein.round()}',
          unit: 'g protein',
          onMinus: () => set(NutritionGoal(kcal: g.kcal, protein: (g.protein - 5).clamp(0, 500), carbs: g.carbs)),
          onPlus: () => set(NutritionGoal(kcal: g.kcal, protein: g.protein + 5, carbs: g.carbs)),
        ),
        const SizedBox(height: 14),
        FieldRow(
          label: 'Carbs · optional',
          value: g.carbs == null ? '–' : '${g.carbs!.round()}',
          unit: 'g',
          muted: g.carbs == null,
          onTap: () async {
            final v = await promptNumber(context, title: 'Carbs', initial: g.carbs, unit: 'g', decimal: false);
            set(NutritionGoal(kcal: g.kcal, protein: g.protein, carbs: v));
          },
        ),
        if (s != null) ...[
          const SectionLabel('Suggestion from your profile'),
          SubText(
            'BMR ${s.bmr.grouped} · TDEE ${s.tdee.grouped}${s.adjustment == 0 ? '' : ' · ${s.adjustment.signedGrouped} for your goal'}'
            ' → ${u.energyWithUnit(s.goal.kcal)}, ${s.goal.protein.round()} g protein.',
            top: 8,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                TextLink('Use suggestion', size: 13, onTap: () => set(s.goal)),
                const SizedBox(width: 20),
                AskAiLink(onTap: () => askAi(context, ref, AiTaskKind.targets, label: 'Suggest daily targets for me')),
              ],
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 22),
          child: Text('“On target” means within ±10 % of the kcal target.', style: AppText.tiny(c)),
        ),
      ],
    );
  }
}
