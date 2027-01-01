import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/approvals/domain/proposal_entity.dart';
import '../../core/approvals/domain/proposal_payloads.dart';
import '../../core/approvals/state/pending_proposals_provider.dart';
import '../../core/approvals/state/proposal_review_provider.dart';
import '../../core/body/domain/body_entry_entity.dart';
import '../../core/exercises/domain/exercise_entity.dart';
import '../../core/schedule/domain/plan_json.dart';
import '../../core/schedule/domain/workout_plan_entity.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../l10n/proposal_text.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/extensions/num_ext.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';
import '../workouts/plan_screen.dart';
import '../workouts/planned_actions.dart';

/// Review one proposal: edit, uncheck items, then approve or reject (F-AP-02 / F-AP-03).
/// Only "Approve" writes, through `ApproveProposalUseCase`.
class ProposalReviewScreen extends ConsumerStatefulWidget {
  const ProposalReviewScreen({super.key, required this.id});
  final int id;

  @override
  ConsumerState<ProposalReviewScreen> createState() => _ProposalReviewScreenState();
}

class _ProposalReviewScreenState extends ConsumerState<ProposalReviewScreen> {
  bool _loaded = false;
  bool _busy = false;

  Future<void> _approve(ProposalKind kind) async {
    final err = ref.read(proposalReviewProvider.notifier).validate();
    if (err != null) {
      context.toast(ExceptionMapper.message(err));
      return;
    }
    if (kind == ProposalKind.delete) {
      final items = ProposalPayloads.included(ref.read(proposalReviewProvider)['items']);
      final effects = items.map(recordEffect).where((e) => e.isNotEmpty);
      if (items.isNotEmpty &&
          !await confirmDelete(
            context,
            items.length == 1 ? recordLabel(items.single) : l10n.recordsCount(items.length),
            message: [l10n.cantBeUndone, ...effects].join('\n'),
          )) {
        return;
      }
      if (!mounted) return;
    }
    setState(() => _busy = true);
    try {
      final result = await ref.read(approveProposalProvider)(
        widget.id,
        editedPayload: ref.read(proposalReviewProvider),
      );
      if (kind == ProposalKind.workoutPlan) await allowReminders(ref);
      if (mounted) {
        context.toast(commitMessage(result));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
      setState(() => _busy = false);
    }
  }

  Future<void> _reject() async {
    await ref.read(rejectProposalProvider)(widget.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(proposalByIdProvider(widget.id)).value;
    if (p == null) return const Scaffold(body: SizedBox.shrink());
    if (!_loaded) {
      _loaded = true;
      Future.microtask(() => ref.read(proposalReviewProvider.notifier).load(p.kind, p.payload));
    }
    final data = ref.watch(proposalReviewProvider);
    final u = ref.watch(unitsProvider);
    final c = context.c;
    return CalmScaffold(
      scroll: true,
      top: TopRow(
        left: BackLink(l10n.back),
        right: Text(l10n.fromAiInline, style: AppText.tiny(c).copyWith(color: c.warn)),
      ),
      bottom: p.isPending
          ? Row(
              children: [
                Expanded(
                  child: OutlinePill(l10n.reject, color: c.mute, onPressed: _busy ? null : _reject),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: PillButton(
                    p.kind == ProposalKind.delete ? l10n.delete : l10n.approve,
                    color: p.kind == ProposalKind.delete ? c.warn : null,
                    onPressed: data.isEmpty ? null : () => _approve(p.kind),
                    busy: _busy,
                  ),
                ),
              ],
            )
          : null,
      children: [
        ScreenTitle(p.displayTitle, size: 24),
        SubText(
          [
            p.kind.label,
            DateFmt.relative(p.createdAt),
            if (!p.isPending) p.status == ProposalStatus.approved ? l10n.approved : l10n.rejected,
            if (p.sourceFile != null) p.sourceFile!.split(RegExp(r'[/\\]')).last,
          ].join(' · '),
        ),
        if (p.kind == ProposalKind.intakeTargets) SubText(p.displaySummary, top: 10),
        if (data.isNotEmpty) ..._body(p, data, u, c, editable: p.isPending),
      ],
    );
  }

  ProposalReviewNotifier get _n => ref.read(proposalReviewProvider.notifier);

  Future<void> _num(String title, num? initial, String unit, void Function(double) set) async {
    final v = await promptNumber(
      context,
      title: title,
      initial: initial?.toDouble(),
      unit: unit,
      decimal: unit != l10n.unitKcal,
    );
    if (v != null) set(v);
  }

  Future<void> _text(String title, String initial, void Function(String) set) async {
    final v = await promptText(context, title: title, initial: initial);
    if (v != null && v.trim().isNotEmpty) set(v.trim());
  }

  List<Map<String, dynamic>> _items(Object? l) => [
    for (final e in (l as List? ?? const [])) (e as Map).cast<String, dynamic>(),
  ];

  List<Widget> _body(Proposal p, Map<String, dynamic> d, Units u, AppColors c, {required bool editable}) {
    switch (p.kind) {
      case ProposalKind.mealLog:
        final dishes = _items(d['dishes']);
        final inc = ProposalPayloads.included(d['dishes']);
        final kcal = inc.fold<double>(0, (a, i) => a + (i['kcal'] as num));
        final prot = inc.fold<double>(0, (a, i) => a + (i['protein_g'] as num));
        return [
          HeroNumber(u.fmtEnergy(kcal), unit: u.e, top: 22),
          HeroLabel(
            [l10n.gramsProtein('${prot.round()}')],
            right: [
              '${d['day'] == Days.today.dayKey ? l10n.relativeDays(0) : DateFmt.dayKey(d['day'])}${d['time'] == null ? '' : ' · ${d['time']}'}',
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Seg<String>(
              values: ProposalPayloads.meals,
              selected: d['meal'] as String,
              label: (m) => l10n.mealTabs(m),
              onChanged: editable ? (m) => _n.setField('meal', m) : (_) {},
            ),
          ),
          Hairlines(top: 14, children: [for (final (i, it) in dishes.indexed) _dishRow(i, it, u, c, editable)]),
          if (editable)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(l10n.dishesHint, style: AppText.tiny(c)),
            ),
        ];
      case ProposalKind.exercises:
        final ex = _items(d['exercises']);
        return [
          Hairlines(
            top: 18,
            children: [
              for (final (i, e) in ex.indexed)
                ListRow(
                  leading: CheckDot(
                    on: e['include'] != false,
                    onTap: editable ? () => _n.toggleItem('exercises', i) : null,
                  ),
                  title: e['name'] as String,
                  subtitle: [
                    if ((e['muscle_groups'] as List).isNotEmpty) (e['muscle_groups'] as List).join(', '),
                    if ((e['equipment'] as String).isNotEmpty) e['equipment'],
                    TrackingType.values.asNameMap()[e['tracking_type']]?.label,
                    if (e['exercise_id'] != null) l10n.alreadyInLibrary,
                  ].nonNulls.join(' · '),
                  muted: e['include'] == false,
                ),
            ],
          ),
        ];
      case ProposalKind.workout:
        return _workout(d, u, editable, 'name');
      case ProposalKind.workoutPlan:
        return [
          Hairlines(
            top: 18,
            children: [for (final (i, it) in _items(d['plans']).indexed) _planRow(i, it, c, editable)],
          ),
        ];
      case ProposalKind.sessionLog:
        final ss = _items(d['sessions']);
        return [
          Hairlines(
            top: 18,
            children: [
              for (final (i, s) in ss.indexed)
                ListRow(
                  leading: CheckDot(
                    on: s['include'] != false,
                    onTap: editable ? () => _n.toggleItem('sessions', i) : null,
                  ),
                  title: sessionName(s['name'] as String),
                  subtitle:
                      '${DateFmt.dayLong(DateTime.parse(s['started_at'] as String))} · '
                      '${_items(s['exercises']).map((e) => '${e['name']} ${(e['sets'] as List).length}×').join(', ')}',
                  muted: s['include'] == false,
                ),
            ],
          ),
        ];
      case ProposalKind.bodyEntry:
        final es = _items(d['entries']);
        return [
          Hairlines(
            top: 18,
            children: [
              for (final (i, e) in es.indexed)
                ListRow(
                  leading: CheckDot(
                    on: e['include'] != false,
                    onTap: editable ? () => _n.toggleItem('entries', i) : null,
                  ),
                  title: DateFmt.dayKey(e['date']),
                  subtitle: [
                    if (e['weight_kg'] != null) u.weightWithUnit((e['weight_kg'] as num).toDouble()),
                    for (final m in Measure.values.skip(1))
                      if (e['${m.name}_cm'] is num)
                        '${l10n.measureInline(m.name)} ${l10n.cmValue((e['${m.name}_cm'] as num).trim)}',
                  ].join(' · '),
                  muted: e['include'] == false,
                ),
            ],
          ),
        ];
      case ProposalKind.intakeTargets:
        return [
          GestureDetector(
            onTap: editable
                ? () => _num(l10n.dailyKcal, d['kcal'] as num, l10n.unitKcal, (v) => _n.setField('kcal', v))
                : null,
            child: HeroNumber(u.fmtEnergy((d['kcal'] as num).toDouble()), unit: u.e, top: 22),
          ),
          HeroLabel([l10n.perDay]),
          FieldRow(
            top: 12,
            label: l10n.protein,
            value: '${(d['protein_g'] as num).round()}',
            unit: l10n.unitG,
            onTap: editable
                ? () => _num(l10n.protein, d['protein_g'] as num, l10n.unitG, (v) => _n.setField('protein_g', v))
                : null,
          ),
          FieldRow(
            label: l10n.carbsOptional,
            value: d['carbs_g'] == null ? '–' : '${(d['carbs_g'] as num).round()}',
            unit: l10n.unitG,
            onTap: editable
                ? () => _num(l10n.carbs, d['carbs_g'] as num?, l10n.unitG, (v) => _n.setField('carbs_g', v))
                : null,
          ),
          if ((d['rationale'] as String).isNotEmpty) SubText(d['rationale'] as String, top: 16),
        ];
      case ProposalKind.edit:
      case ProposalKind.delete:
        return [
          if (d['rationale'] is String) SubText(d['rationale'] as String, top: 16),
          Hairlines(
            top: 18,
            children: [for (final (i, it) in _items(d['items']).indexed) _changeRow(i, it, c, editable)],
          ),
        ];
    }
  }

  /// One plan: the old one struck through, the new one below. Tap to change it.
  Widget _planRow(int i, Map<String, dynamic> it, AppColors c, bool editable) {
    final on = it['include'] != false;
    final before = planBefore(it);
    final replaces = (it['replaces'] as List? ?? const []).join(', ');
    final isOrder = it['type'] == 'order';
    return ListRow(
      leading: CheckDot(on: on, onTap: editable ? () => _n.toggleItem('plans', i) : null),
      title: planLabel(it),
      muted: !on,
      onTap: editable ? () => _editPlan(i, it) : null,
      below: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          if (before != null) Text(before, style: AppText.small(c).copyWith(decoration: TextDecoration.lineThrough)),
          Text(planText(it), style: TextStyle(fontSize: 14, color: c.text)),
          if (it['start'] != null) Text(l10n.planFrom(DateFmt.dayKey(it['start'])), style: AppText.tiny(c)),
          if (isOrder && replaces.isNotEmpty)
            Text(l10n.planReplaces(replaces), style: AppText.small(c).copyWith(color: c.warn)),
        ],
      ),
    );
  }

  Future<void> _editPlan(int i, Map<String, dynamic> it) async {
    final picked = await Routes.push<(WorkoutPlan?,)>(
      context,
      PlanScreen(
        title: planLabel(it),
        plan: planFromPayload(it),
        modes: it['type'] == 'order'
            ? const [PlanMode.order]
            : const [PlanMode.off, PlanMode.weekdays, PlanMode.interval],
      ),
    );
    if (picked == null || !mounted) return;
    for (final e in planToPayload(picked.$1).entries) {
      _n.setItemField('plans', i, e.key, e.value);
    }
  }

  /// One record to change (old → new per field) or to delete (with what goes along with it).
  Widget _changeRow(int i, Map<String, dynamic> it, AppColors c, bool editable) {
    final on = it['include'] != false;
    final effect = recordEffect(it);
    return ListRow(
      leading: CheckDot(on: on, onTap: editable ? () => _n.toggleItem('items', i) : null),
      title: recordLabel(it),
      subtitle: recordDetail(it),
      muted: !on,
      below: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final f in describeChanges(it)) ...[
            const SizedBox(height: 8),
            Text(f.label, style: AppText.tiny(c)),
            if (f.before.contains('\n') || f.after.contains('\n')) ...[
              Text(f.before, style: AppText.small(c).copyWith(decoration: TextDecoration.lineThrough)),
              Text(f.after, style: TextStyle(fontSize: 14, color: c.text)),
            ] else
              Text('${f.before} → ${f.after}', style: TextStyle(fontSize: 14, color: c.text)),
          ],
          if (effect.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(effect, style: AppText.small(c).copyWith(color: c.warn)),
            ),
        ],
      ),
    );
  }

  List<Widget> _workout(Map<String, dynamic> w, Units u, bool editable, String nameKey) => [
    if (editable)
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: TextLink(
          l10n.rename,
          size: 13,
          onTap: () => _text(l10n.workoutName, w[nameKey] as String, (v) => _n.setField(nameKey, v)),
        ),
      ),
    Hairlines(
      top: 14,
      children: [for (final e in _items(w['exercises'])) ListRow(title: e['name'] as String, subtitle: _target(e, u))],
    ),
  ];

  String _target(Map<String, dynamic> e, Units u) => [
    '${e['sets']} × ${e['reps'] ?? (e['duration_sec'] != null ? formatDuration(e['duration_sec'] as int) : e['distance'] ?? '–')}',
    if (e['weight_kg'] != null) u.weightWithUnit((e['weight_kg'] as num).toDouble()),
    if (e['exercise_id'] == null) l10n.newExerciseInline,
  ].join(' · ');

  /// One proposed dish: include dot, values, and the user's own "Save for later" switch (the AI can't set it).
  Widget _dishRow(int i, Map<String, dynamic> it, Units u, AppColors c, bool editable) {
    final on = it['include'] != false;
    final grams = it['grams'] as num?;
    final ingredients = it['ingredients'] as String? ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListRow(
          leading: CheckDot(on: on, onTap: editable ? () => _n.toggleItem('dishes', i) : null),
          title: it['name'] as String,
          subtitle: [
            if (grams != null) l10n.gramsValue('${grams.round()}'),
            macroLine((it['protein_g'] as num).toDouble(), (it['carbs_g'] as num).toDouble()),
            if (ingredients.isNotEmpty) ingredients,
          ].join(' · '),
          trailingText: u.fmtEnergy((it['kcal'] as num).toDouble()),
          muted: !on,
          onTap: editable ? () => _editDish(i, it) : null,
        ),
        if (on && editable)
          SwitchRow(
            title: l10n.saveForLater,
            padding: const EdgeInsets.only(left: 32, top: 10, bottom: 10),
            value: it['save'] == true,
            onChanged: (v) => _n.setItemField('dishes', i, 'save', v),
          ),
      ],
    );
  }

  Future<void> _editDish(int i, Map<String, dynamic> it) async {
    final grams = it['grams'] as num?;
    final a = await pickOne<String>(
      context,
      title: it['name'] as String,
      values: [if (grams != null) 'grams', 'kcal', 'protein', 'name'],
      label: (a) => switch (a) {
        'grams' => l10n.changeAmount,
        'kcal' => l10n.changeEnergy,
        'protein' => l10n.changeProtein,
        _ => l10n.rename,
      },
    );
    if (!mounted || a == null) return;
    switch (a) {
      case 'grams':
        await _num(it['name'] as String, grams, l10n.unitG, (v) {
          if (v <= 0) return;
          final f = v / grams!;
          for (final k in const ['kcal', 'protein_g', 'carbs_g', 'fat_g']) {
            _n.setItemField('dishes', i, k, (it[k] as num) * f);
          }
          _n.setItemField('dishes', i, 'grams', v);
        });
      case 'kcal':
        await _num(l10n.energy, it['kcal'] as num, l10n.unitKcal, (v) => _n.setItemField('dishes', i, 'kcal', v));
      case 'protein':
        await _num(
          l10n.protein,
          it['protein_g'] as num,
          l10n.unitG,
          (v) => _n.setItemField('dishes', i, 'protein_g', v),
        );
      default:
        await _text(l10n.name, it['name'] as String, (v) => _n.setItemField('dishes', i, 'name', v));
    }
  }
}
