import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/approvals/domain/proposal_entity.dart';
import '../../core/approvals/domain/proposal_payloads.dart';
import '../../core/approvals/domain/record_change_usecases.dart';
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

  Future<void> _approve(ProposalKind kind) async {
    final err = ref.read(proposalReviewProvider.notifier).validate();
    if (err != null) {
      context.toast(err.replaceFirst('ValidationException: ', ''));
      return;
    }
    if (kind == ProposalKind.delete) {
      final items = ProposalPayloads.included(ref.read(proposalReviewProvider)['items']);
      final effects = items.map((i) => i['effect'] as String).where((e) => e.isNotEmpty);
      if (items.isNotEmpty &&
          !await confirmDelete(
            context,
            items.length == 1 ? items.single['label'] as String : '${items.length} records',
            message: ['This can\'t be undone.', ...effects].join('\n'),
          )) {
        return;
      }
      if (!mounted) return;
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
        right: Text('from AI', style: AppText.tiny(c).copyWith(color: c.warn)),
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
                  child: PillButton(
                    p.kind == ProposalKind.delete ? 'Delete' : 'Approve',
                    color: p.kind == ProposalKind.delete ? c.warn : null,
                    onPressed: data.isEmpty ? null : () => _approve(p.kind),
                    busy: _busy,
                  ),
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
            if (p.sourceFile != null) p.sourceFile!.split(RegExp(r'[/\\]')).last,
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
        final dishes = _items(d['dishes']);
        final inc = ProposalPayloads.included(d['dishes']);
        final kcal = inc.fold<double>(0, (a, i) => a + (i['kcal'] as num));
        final prot = inc.fold<double>(0, (a, i) => a + (i['protein_g'] as num));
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
          Hairlines(top: 14, children: [for (final (i, it) in dishes.indexed) _dishRow(i, it, u, c, editable)]),
          if (editable)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Each dish becomes its own entry. Tap one to change it, the dot to leave it out.',
                style: AppText.tiny(c),
              ),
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
      case ProposalKind.edit:
      case ProposalKind.delete:
        return [
          Hairlines(
            top: 18,
            children: [for (final (i, it) in _items(d['items']).indexed) _changeRow(i, it, c, editable)],
          ),
        ];
    }
  }

  /// One record to change (old → new per field) or to delete (with what goes along with it).
  Widget _changeRow(int i, Map<String, dynamic> it, AppColors c, bool editable) {
    final on = it['include'] != false;
    final effect = it['effect'] as String;
    return ListRow(
      leading: CheckDot(on: on, onTap: editable ? () => _n.toggleItem('items', i) : null),
      title: it['label'] as String,
      subtitle: it['detail'] as String,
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
          'Rename',
          size: 13,
          onTap: () => _text('Workout name', w[nameKey] as String, (v) => _n.setField(nameKey, v)),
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
    if (e['exercise_id'] == null) 'new exercise',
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
            if (grams != null) '${grams.round()} g',
            macroLine((it['protein_g'] as num).toDouble(), (it['carbs_g'] as num).toDouble()),
            if (ingredients.isNotEmpty) ingredients,
          ].join(' · '),
          trailingText: u.fmtEnergy((it['kcal'] as num).toDouble()),
          muted: !on,
          onTap: editable ? () => _editDish(i, it) : null,
        ),
        if (on && editable)
          SwitchRow(
            title: 'Save for later',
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
        'grams' => 'Change amount · values follow',
        'kcal' => 'Change energy',
        'protein' => 'Change protein',
        _ => 'Rename',
      },
    );
    if (!mounted || a == null) return;
    switch (a) {
      case 'grams':
        await _num(it['name'] as String, grams, 'g', (v) {
          if (v <= 0) return;
          final f = v / grams!;
          for (final k in const ['kcal', 'protein_g', 'carbs_g', 'fat_g']) {
            _n.setItemField('dishes', i, k, (it[k] as num) * f);
          }
          _n.setItemField('dishes', i, 'grams', v);
        });
      case 'kcal':
        await _num('Energy', it['kcal'] as num, 'kcal', (v) => _n.setItemField('dishes', i, 'kcal', v));
      case 'protein':
        await _num('Protein', it['protein_g'] as num, 'g', (v) => _n.setItemField('dishes', i, 'protein_g', v));
      default:
        await _text('Name', it['name'] as String, (v) => _n.setItemField('dishes', i, 'name', v));
    }
  }
}
