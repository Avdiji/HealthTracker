import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/approvals/domain/proposal_entity.dart';
import '../../core/approvals/domain/proposal_payloads.dart';
import '../../core/approvals/state/pending_proposals_provider.dart';
import '../../core/approvals/state/proposal_review_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/extensions/num_ext.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';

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

  Future<void> _approve() async {
    final err = ref.read(proposalReviewProvider.notifier).validate();
    if (err != null) {
      context.toast(err.replaceFirst('ValidationException: ', ''));
      return;
    }
    setState(() => _busy = true);
    try {
      final msg = await ref.read(approveProposalProvider)(widget.id, editedPayload: ref.read(proposalReviewProvider));
      if (mounted) {
        context.toast(msg);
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
        left: const BackLink('Back'),
        right: Text('from Claude', style: AppText.tiny(c).copyWith(color: c.warn)),
      ),
      bottom: p.isPending
          ? Row(
              children: [
                Expanded(
                  child: OutlinePill('Reject', color: c.mute, onPressed: _busy ? null : _reject),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: PillButton('Approve', onPressed: data.isEmpty ? null : _approve, busy: _busy),
                ),
              ],
            )
          : null,
      children: [
        ScreenTitle(p.title, size: 24),
        SubText(
          [
            p.kind.label,
            '${DateFmt.relativeDays(p.createdAt)} ${DateFmt.time(p.createdAt)}',
            if (!p.isPending) p.status.name,
            if (p.sourceFile != null) p.sourceFile!,
          ].join(' · '),
        ),
        if (p.summary.isNotEmpty && p.kind == ProposalKind.intakeTargets) SubText(p.summary, top: 10),
        if (data.isNotEmpty) ..._body(p, data, u, c, editable: p.isPending),
      ],
    );
  }

  ProposalReviewNotifier get _n => ref.read(proposalReviewProvider.notifier);

  Future<void> _num(String title, num? initial, String unit, void Function(double) set) async {
    final v = await promptNumber(context, title: title, initial: initial?.toDouble(), unit: unit);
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
        final items = _items(d['items']);
        final inc = ProposalPayloads.included(d['items']);
        final kcal = inc.fold<double>(0, (a, i) => a + ProposalPayloads.itemKcal(i));
        final prot = inc.fold<double>(0, (a, i) => a + ProposalPayloads.itemMacro(i, 'protein'));
        return [
          HeroNumber(u.fmtEnergy(kcal), unit: u.e, top: 22),
          HeroLabel(
            ['${prot.round()} g protein'],
            right: [
              '${d['day'] == Days.today.dayKey ? 'today' : d['day']}${d['time'] == null ? '' : ' · ${d['time']}'}',
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Seg<String>(
              values: ProposalPayloads.meals,
              selected: d['meal'] as String,
              label: (m) => m[0].toUpperCase() + m.substring(1),
              onChanged: editable ? (m) => _n.setField('meal', m) : (_) {},
            ),
          ),
          Hairlines(top: 14, children: [for (final (i, it) in items.indexed) _itemRow('items', i, it, u, editable)]),
          if (editable)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text('Tap grams to change, the dot to leave an item out.', style: AppText.tiny(c)),
            ),
        ];
      case ProposalKind.food:
        return [
          const SizedBox(height: 16),
          FieldRow(
            label: 'Name',
            value: d['name'] as String,
            onTap: editable ? () => _text('Name', d['name'] as String, (v) => _n.setField('name', v)) : null,
          ),
          if ((d['brand'] as String).isNotEmpty) FieldRow(label: 'Brand', value: d['brand'] as String),
          for (final (k, label) in const [
            ('kcal_per_100g', 'Energy / 100 g'),
            ('protein_per_100g', 'Protein / 100 g'),
            ('carbs_per_100g', 'Carbs / 100 g'),
            ('fat_per_100g', 'Fat / 100 g'),
          ])
            FieldRow(
              label: label,
              value: (d[k] as num).trim,
              unit: k.startsWith('kcal') ? 'kcal' : 'g',
              onTap: editable
                  ? () => _num(label, d[k] as num, k.startsWith('kcal') ? 'kcal' : 'g', (v) => _n.setField(k, v))
                  : null,
            ),
          for (final s in _items(d['servings']))
            FieldRow(label: 'Serving', value: '${s['label']} · ${(s['grams'] as num).trim} g'),
        ];
      case ProposalKind.dish:
        final ings = _items(d['ingredients']);
        final inc = ProposalPayloads.included(d['ingredients']);
        final total = inc.fold<double>(0, (a, i) => a + ProposalPayloads.itemKcal(i));
        final servings = (d['servings'] as num).toDouble();
        return [
          HeroNumber(u.fmtEnergy(total / servings), unit: '${u.e} / serving', top: 22),
          StepperValue(
            top: 18,
            value: servings.trim,
            unit: 'servings',
            onMinus: editable && servings > 1 ? () => _n.setField('servings', servings - 1) : null,
            onPlus: editable ? () => _n.setField('servings', servings + 1) : null,
          ),
          Hairlines(
            top: 14,
            children: [for (final (i, it) in ings.indexed) _itemRow('ingredients', i, it, u, editable)],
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
                    e['tracking_type'],
                    if (e['exercise_id'] != null) 'already in library',
                  ].join(' · '),
                  muted: e['include'] == false,
                ),
            ],
          ),
        ];
      case ProposalKind.workout:
        return _workout(d, u, editable, 'name');
      case ProposalKind.plan:
        final workouts = _items(d['workouts']);
        return [
          SubText(
            '${d['weeks']} weeks from ${d['start_date']}${(d['goal'] as String).isEmpty ? '' : ' · ${d['goal']}'}',
            top: 10,
          ),
          ListRow(
            title: 'Make it the active plan',
            trailing: CalmSwitch(
              value: d['make_active'] != false,
              onChanged: editable ? (v) => _n.setField('make_active', v) : null,
            ),
          ),
          const SectionLabel('Week'),
          Hairlines(
            top: 6,
            children: [
              for (final day in _items(d['days']))
                ListRow(
                  title: DateFmt.weekdayLong(day['weekday'] as int),
                  subtitle:
                      '${day['workout'] ?? 'workout #${day['workout_id']}'}${day['time'] == null ? '' : ' · ${day['time']}'}',
                ),
            ],
          ),
          for (final w in workouts) ...[
            SectionLabel(w['name'] as String),
            Hairlines(
              top: 6,
              children: [
                for (final e in _items(w['exercises'])) ListRow(title: e['name'] as String, subtitle: _target(e, u)),
              ],
            ),
          ],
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
                  title: s['name'] as String,
                  subtitle:
                      '${DateFmt.dayLong(DateTime.parse(s['started_at'] as String))} · ${s['duration_min']} min · '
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
                  title: e['date'] as String,
                  subtitle: [
                    if (e['weight_kg'] != null) u.weightWithUnit((e['weight_kg'] as num).toDouble()),
                    for (final k in const ['waist', 'chest', 'arm', 'hips'])
                      if (e['${k}_cm'] != null) '$k ${(e['${k}_cm'] as num).trim} cm',
                  ].join(' · '),
                  muted: e['include'] == false,
                ),
            ],
          ),
        ];
      case ProposalKind.intakeTargets:
        return [
          GestureDetector(
            onTap: editable ? () => _num('Daily kcal', d['kcal'] as num, 'kcal', (v) => _n.setField('kcal', v)) : null,
            child: HeroNumber(u.fmtEnergy((d['kcal'] as num).toDouble()), unit: u.e, top: 22),
          ),
          const HeroLabel(['per day']),
          FieldRow(
            top: 12,
            label: 'Protein',
            value: '${(d['protein_g'] as num).round()}',
            unit: 'g',
            onTap: editable
                ? () => _num('Protein', d['protein_g'] as num, 'g', (v) => _n.setField('protein_g', v))
                : null,
          ),
          FieldRow(
            label: 'Carbs · optional',
            value: d['carbs_g'] == null ? '–' : '${(d['carbs_g'] as num).round()}',
            unit: 'g',
            onTap: editable ? () => _num('Carbs', d['carbs_g'] as num?, 'g', (v) => _n.setField('carbs_g', v)) : null,
          ),
          if ((d['rationale'] as String).isNotEmpty) SubText(d['rationale'] as String, top: 16),
        ];
    }
  }

  List<Widget> _workout(Map<String, dynamic> w, Units u, bool editable, String nameKey) => [
    if (editable)
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: TextLink(
          'Rename',
          size: 13,
          onTap: () => _text('Workout name', w[nameKey] as String, (v) => _n.setField(nameKey, v)),
        ),
      ),
    SubText('Rest ${formatDuration(w['default_rest_sec'] as int)} by default', top: 10),
    Hairlines(
      top: 14,
      children: [for (final e in _items(w['exercises'])) ListRow(title: e['name'] as String, subtitle: _target(e, u))],
    ),
  ];

  String _target(Map<String, dynamic> e, Units u) => [
    '${e['sets']} × ${e['reps'] ?? (e['duration_sec'] != null ? formatDuration(e['duration_sec'] as int) : e['distance'] ?? '–')}',
    if (e['weight_kg'] != null) u.weightWithUnit((e['weight_kg'] as num).toDouble()),
    if (e['rest_sec'] != null) 'rest ${formatDuration(e['rest_sec'] as int)}',
    if (e['exercise_id'] == null) 'new exercise',
  ].join(' · ');

  Widget _itemRow(String key, int i, Map<String, dynamic> it, Units u, bool editable) {
    final on = it['include'] != false;
    return ListRow(
      leading: CheckDot(on: on, onTap: editable ? () => _n.toggleItem(key, i) : null),
      title: it['name'] as String,
      subtitle:
          '${(it['grams'] as num).round()} g · ${macroLine(ProposalPayloads.itemMacro(it, 'protein'), ProposalPayloads.itemMacro(it, 'carbs'))}'
          '${it['food_id'] != null ? ' · my food' : ''}',
      trailingText: u.fmtEnergy(ProposalPayloads.itemKcal(it)),
      muted: !on,
      onTap: editable
          ? () => _num(
              it['name'] as String,
              it['grams'] as num,
              'g',
              (v) => v > 0 ? _n.setItemField(key, i, 'grams', v) : null,
            )
          : null,
    );
  }
}
