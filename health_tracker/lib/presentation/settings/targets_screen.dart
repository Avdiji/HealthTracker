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
      top: TopRow(left: BackLink(l10n.navMe)),
      bottom: PillButton(
        l10n.saveTargets,
        onPressed: _g == null
            ? null
            : () async {
                await ref.read(saveGoalProvider)(_g!);
                if (context.mounted) Navigator.pop(context);
              },
      ),
      children: [
        ScreenTitle(l10n.dailyTargets),
        GestureDetector(
          onTap: () async {
            final v = await promptNumber(
              context,
              title: l10n.dailyUnit(u.e),
              initial: u.energyOut(g.kcal),
              unit: u.e,
              decimal: false,
            );
            if (v != null && v > 0) set(NutritionGoal(kcal: u.energyIn(v), protein: g.protein, carbs: g.carbs));
          },
          child: HeroNumber(u.fmtEnergy(g.kcal), unit: u.e, top: 26),
        ),
        HeroLabel([l10n.perDay], right: [if (s != null) l10n.suggestedKcal(u.fmtEnergy(s.goal.kcal))]),
        StepperValue(
          top: 26,
          value: '${g.protein.round()}',
          unit: l10n.unitGramsProtein,
          onMinus: () => set(NutritionGoal(kcal: g.kcal, protein: (g.protein - 5).clamp(0, 500), carbs: g.carbs)),
          onPlus: () => set(NutritionGoal(kcal: g.kcal, protein: g.protein + 5, carbs: g.carbs)),
        ),
        const SizedBox(height: 14),
        FieldRow(
          label: l10n.carbsOptional,
          value: g.carbs == null ? '–' : '${g.carbs!.round()}',
          unit: l10n.unitG,
          muted: g.carbs == null,
          onTap: () async {
            final v = await promptNumber(
              context,
              title: l10n.carbs,
              initial: g.carbs,
              unit: l10n.unitG,
              decimal: false,
            );
            set(NutritionGoal(kcal: g.kcal, protein: g.protein, carbs: v));
          },
        ),
        if (s != null) ...[
          SectionLabel(l10n.suggestionFromProfile),
          SubText(
            s.adjustment == 0
                ? l10n.suggestionLine(
                    s.bmr.grouped,
                    s.tdee.grouped,
                    u.energyWithUnit(s.goal.kcal),
                    '${s.goal.protein.round()}',
                  )
                : l10n.suggestionLineGoal(
                    s.bmr.grouped,
                    s.tdee.grouped,
                    s.adjustment.signedGrouped,
                    u.energyWithUnit(s.goal.kcal),
                    '${s.goal.protein.round()}',
                  ),
            top: 8,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                TextLink(l10n.useSuggestion, size: 13, onTap: () => set(s.goal)),
                const SizedBox(width: 20),
                AskAiLink(onTap: () => askAi(context, ref, AiTaskKind.targets, label: l10n.suggestTargetsForMe)),
              ],
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 22),
          child: Text(l10n.onTargetHint, style: AppText.tiny(c)),
        ),
      ],
    );
  }
}
