import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/approvals/domain/proposal_entity.dart';
import '../../core/approvals/state/pending_proposals_provider.dart';
import '../../core/dishes/state/dish_provider.dart';
import '../../core/foods/state/food_search_provider.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../core/nutrition/state/daily_log_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/formatters/units.dart';
import '../approvals/proposal_review_screen.dart';
import '../common/widgets/widgets.dart';
import '../dishes/dish_list_screen.dart';
import 'add_food_screen.dart';
import 'widgets/activity_sheet.dart';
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
    final dishes = ref.watch(dishCountProvider).value ?? 0;
    final foods = ref.watch(foodCountProvider).value ?? 0;
    final nextMeal = Meal.values.firstWhere(
      (m) => s.entries.every((e) => e.meal != m),
      orElse: () => Meal.forTime(DateTime.now()),
    );

    return CalmScaffold(
      embedded: true,
      top: TopRow(
        left: Row(
          children: [
            GestureDetector(
              onTap: () => setState(() => _day = _day.addDays(-1)),
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Text('‹', style: TextStyle(fontSize: 18, color: c.mute)),
              ),
            ),
            TopLabel(
              _day.isToday ? 'Today · ${DateFmt.dayLong(_day)}' : DateFmt.dayLong(_day),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _day,
                  firstDate: DateTime(2020),
                  lastDate: Days.today,
                );
                if (d != null) setState(() => _day = d);
              },
            ),
            if (!_day.isToday)
              GestureDetector(
                onTap: () => setState(() => _day = _day.addDays(1)),
                child: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Text('›', style: TextStyle(fontSize: 18, color: c.mute)),
                ),
              ),
          ],
        ),
        right: TextLink('＋ Activity', size: 13, onTap: () => showActivitySheet(context, day: _day)),
      ),
      bottom: PillButton(
        'Add food',
        onPressed: () => Routes.push(context, AddFoodScreen(meal: nextMeal, day: _day)),
      ),
      children: [
        HeroNumber(u.fmtEnergy(eaten.kcal)),
        HeroLabel(
          ['${u.e} eaten'],
          right: goal == null
              ? null
              : eaten.kcal <= goal.kcal
              ? [Bold(u.fmtEnergy(goal.kcal - eaten.kcal)), ' left of ${u.fmtEnergy(goal.kcal)}']
              : [Bold(u.fmtEnergy(eaten.kcal - goal.kcal)), ' over ${u.fmtEnergy(goal.kcal)}'],
          rightColor: goal != null && eaten.kcal > goal.kcal ? c.amber : null,
        ),
        const SizedBox(height: 6),
        MacroBar(
          label: 'Protein',
          fraction: goal == null ? null : eaten.protein / goal.protein,
          value: goal == null ? '${eaten.protein.round()} g' : '${eaten.protein.round()} / ${goal.protein.round()} g',
        ),
        MacroBar(
          label: 'Carbs',
          fraction: goal?.carbs == null ? null : eaten.carbs / goal!.carbs!,
          value: goal?.carbs == null
              ? '${eaten.carbs.round()} g'
              : '${eaten.carbs.round()} / ${goal!.carbs!.round()} g',
        ),
        if (settings?.showFat ?? false) MacroBar(label: 'Fat', fraction: null, value: '${eaten.fat.round()} g'),
        if (s.out != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'Burned ≈ ${u.energyWithUnit(s.out!.total)} · '
              '${s.out!.workouts > 0 ? 'workouts ${u.fmtEnergy(s.out!.workouts)} · ' : ''}'
              '${s.out!.activities > 0 ? 'activities ${u.fmtEnergy(s.out!.activities)}' : 'BMR + everyday'}',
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
                  subtitle: '${p.payload['title']} · from Claude',
                  trailing: const Tag('Review', tone: TagTone.warn),
                  onTap: () => Routes.push(context, ProposalReviewScreen(id: p.id!)),
                ),
              _mealRow(context, meal, s.entries.where((e) => e.meal == meal).toList(), u, settings?.showFat ?? false),
            ],
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: GestureDetector(
            onTap: () => Routes.push(context, const DishListScreen()),
            child: Text('My dishes $dishes · My foods $foods', style: AppText.small(c)),
          ),
        ),
      ],
    );
  }

  Widget _mealRow(BuildContext context, Meal meal, List<FoodLogEntry> entries, Units u, bool fat) {
    if (entries.isEmpty) {
      return ListRow(
        title: meal.label,
        subtitle: 'nothing yet',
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
