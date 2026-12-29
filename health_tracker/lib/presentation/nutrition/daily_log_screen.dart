import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/approvals/domain/proposal_entity.dart';
import '../../core/approvals/state/pending_proposals_provider.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../core/nutrition/state/daily_log_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../l10n/proposal_text.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/formatters/units.dart';
import '../approvals/proposal_review_screen.dart';
import '../common/widgets/widgets.dart';
import '../saved_foods/saved_list_screen.dart';
import 'add_food_screen.dart';
import 'widgets/meal_sheet.dart';

/// Food tab: kcal eaten, macro bars and the day's meals (F-NU-01 / F-NU-02 / F-NU-05).
class DailyLogScreen extends ConsumerStatefulWidget {
  const DailyLogScreen({super.key});

  @override
  ConsumerState<DailyLogScreen> createState() => _DailyLogScreenState();
}

class _DailyLogScreenState extends ConsumerState<DailyLogScreen> {
  DateTime _day = Days.today;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final settings = ref.watch(settingsProvider).value;
    final s = ref.watch(daySummaryProvider(_day));
    final eaten = s.eaten;
    final goal = s.goal;
    final pending = (ref.watch(pendingProposalsProvider).value ?? const <Proposal>[])
        .where((p) => p.kind == ProposalKind.mealLog && p.payload['day'] == _day.dayKey)
        .toList();
    final nextMeal = Meal.values.firstWhere(
      (m) => s.entries.every((e) => e.meal != m),
      orElse: () => Meal.forTime(DateTime.now()),
    );

    final screen = CalmScaffold(
      embedded: true,
      top: TopRow(
        left: PeriodLabel(
          DateFmt.dayLong(_day),
          date: _day,
          atPresent: _day.isToday,
          onChanged: (d) => setState(() => _day = d),
        ),
        right: TextLink(l10n.saved, size: 13, onTap: () => Routes.push(context, const SavedListScreen())),
      ),
      bottom: PillButton(
        l10n.addFood,
        onPressed: () => Routes.push(context, AddFoodScreen(meal: nextMeal, day: _day)),
      ),
      children: [
        HeroNumber(u.fmtEnergy(eaten.kcal)),
        HeroLabel(
          [l10n.eatenUnit(u.e)],
          right: goal == null
              ? null
              : eaten.kcal <= goal.kcal
              ? [Bold(u.fmtEnergy(goal.kcal - eaten.kcal)), ' ${l10n.leftOf(u.fmtEnergy(goal.kcal))}']
              : [Bold(u.fmtEnergy(eaten.kcal - goal.kcal)), ' ${l10n.overTotal(u.fmtEnergy(goal.kcal))}'],
          rightColor: goal != null && eaten.kcal > goal.kcal ? c.amber : null,
        ),
        const SizedBox(height: 6),
        MacroBar(
          label: l10n.protein,
          fraction: goal == null ? null : eaten.protein / goal.protein,
          value: goal == null
              ? l10n.gramsValue('${eaten.protein.round()}')
              : l10n.gramsOfGoal('${eaten.protein.round()}', '${goal.protein.round()}'),
        ),
        MacroBar(
          label: l10n.carbsShort,
          fraction: goal?.carbs == null ? null : eaten.carbs / goal!.carbs!,
          value: goal?.carbs == null
              ? l10n.gramsValue('${eaten.carbs.round()}')
              : l10n.gramsOfGoal('${eaten.carbs.round()}', '${goal!.carbs!.round()}'),
        ),
        if (settings?.showFat ?? false)
          MacroBar(label: l10n.fat, fraction: null, value: l10n.gramsValue('${eaten.fat.round()}')),
        if (s.out != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              l10n.burnedLine(
                u.energyWithUnit(s.out!.total),
                [
                  if (s.out!.workouts > 0) l10n.burnedWorkouts(u.fmtEnergy(s.out!.workouts)),
                  if (s.out!.activities > 0) l10n.burnedActivities(u.fmtEnergy(s.out!.activities)) else l10n.burnedBase,
                ].join(' · '),
              ),
              style: AppText.tiny(c),
            ),
          ),
        Hairlines(
          top: 24,
          children: [
            for (final meal in Meal.values) ...[
              for (final p in pending.where((p) => p.payload['meal'] == meal.name))
                ListRow(
                  title: meal.label,
                  subtitle: '${p.dishTitle} · ${l10n.fromAiInline}',
                  trailing: Tag(l10n.review, tone: TagTone.warn),
                  onTap: () => Routes.push(context, ProposalReviewScreen(id: p.id!)),
                ),
              _mealRow(context, meal, s.entries.where((e) => e.meal == meal).toList(), u, settings?.showFat ?? false),
            ],
          ],
        ),
      ],
    );
    return PeriodSwipe(
      atPresent: _day.isToday,
      onShift: (dir) => setState(() => _day = _day.addDays(dir)),
      child: screen,
    );
  }

  Widget _mealRow(BuildContext context, Meal meal, List<FoodLogEntry> entries, Units u, bool fat) {
    if (entries.isEmpty) {
      return ListRow(
        title: meal.label,
        subtitle: l10n.nothingYet,
        muted: true,
        trailingText: '＋',
        trailingAccent: true,
        onTap: () => Routes.push(context, AddFoodScreen(meal: meal, day: _day)),
      );
    }
    final names = {for (final e in entries) e.groupTitle ?? e.name}.toList();
    final p = entries.fold<double>(0, (a, e) => a + e.macros.protein);
    final cb = entries.fold<double>(0, (a, e) => a + e.macros.carbs);
    final f = entries.fold<double>(0, (a, e) => a + e.macros.fat);
    final kcal = entries.fold<double>(0, (a, e) => a + e.macros.kcal);
    return ListRow(
      title: meal.label,
      subtitle:
          '${names.length == 1 ? names.first : '${names.first} +${names.length - 1}'} · ${macroLine(p, cb, fat ? f : null)}',
      trailingText: u.fmtEnergy(kcal),
      onTap: () => showMealSheet(context, day: _day, meal: meal),
    );
  }
}
