import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/sessions/domain/session_entity.dart';
import '../../core/sessions/state/session_history_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';

/// Session summary: sets, volume, PRs, kcal (estimated from the sets, editable), sets per exercise (F-WO-05).
class SessionSummaryScreen extends ConsumerWidget {
  const SessionSummaryScreen({super.key, required this.id, this.justFinished = false});
  final int id;
  final bool justFinished;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(unitsProvider);
    return AsyncView(
      ref.watch(sessionByIdProvider(id)),
      builder: (s) {
        if (s == null) return const Scaffold(body: SizedBox.shrink());
        return CalmScaffold(
          scroll: true,
          top: TopRow(
            left: justFinished ? CloseLink(onTap: () => Navigator.pop(context)) : const BackLink('Back'),
            right: Row(
              children: [
                TextLink('···', size: 16, onTap: () => _more(context, ref, s)),
                DeleteButton(
                  'Delete logged workout',
                  onTap: () async {
                    if (!await confirmDelete(context, s.name, message: 'Its logged sets are deleted too.')) return;
                    await ref.read(deleteSessionProvider)(s.id!);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
          bottom: justFinished ? PillButton('Done', onPressed: () => Navigator.pop(context)) : null,
          children: _body(context, ref, s, u),
        );
      },
    );
  }

  List<Widget> _body(BuildContext context, WidgetRef ref, Session s, Units u) {
    final c = context.c;
    return [
      if (justFinished) const ScreenTitle('Workout done', top: 34) else ScreenTitle(s.name, top: 34),
      SubText('${justFinished ? '${s.name} · ' : ''}${DateFmt.dayLong(s.startedAt)}'),
      StatsRow(top: 26, [
        ('${s.sets.length}', s.sets.length == 1 ? 'set' : 'sets'),
        if (s.volume > 0) (u.fmtWeight(s.volume), '${u.w} volume'),
        ('${s.prCount}', s.prCount == 1 ? 'PR' : 'PRs'),
      ]),
      FieldRow(
        top: 18,
        label: s.kcalManual ? 'Burned · set by you' : 'Burned · estimated from your sets',
        value: s.kcalBurned == null ? '–' : u.fmtEnergy(s.kcalBurned!),
        unit: u.e,
        onTap: () async {
          final v = await promptNumber(
            context,
            title: 'Burned',
            initial: s.kcalBurned == null ? null : u.energyOut(s.kcalBurned!),
            unit: u.e,
            decimal: false,
          );
          if (v != null) await ref.read(updateSessionProvider)(s.copyWith(kcalBurned: u.energyIn(v), kcalManual: true));
        },
      ),
      for (final g in s.byExercise) ...[
        SectionLabel(g.first.exerciseName),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              for (final set in g)
                Text(
                  set.label(w: u.fmtWeight, unit: u.w),
                  style: AppText.body(c)
                      .copyWith(color: set.isPr ? c.amber : c.text, fontWeight: set.isPr ? FontWeight.w500 : null),
                ),
            ],
          ),
        ),
      ],
      if (s.sets.isEmpty) const EmptyState('No sets logged.'),
      if (s.notes.isNotEmpty) ...[const SectionLabel('Notes'), SubText(s.notes, top: 8)],
    ];
  }

  Future<void> _more(BuildContext context, WidgetRef ref, Session s) async {
    final a = await pickOne<String>(
      context,
      title: s.name,
      values: const ['rename', 'notes', 'kcal'],
      label: (a) => switch (a) {
        'rename' => 'Rename',
        'notes' => 'Edit notes',
        _ => 'Re-estimate burned energy',
      },
    );
    if (!context.mounted || a == null) return;
    switch (a) {
      case 'rename':
        final t = await promptText(context, title: 'Name', initial: s.name);
        if (t != null && t.trim().isNotEmpty) await ref.read(updateSessionProvider)(s.copyWith(name: t.trim()));
      case 'notes':
        final t = await promptText(context, title: 'Notes', initial: s.notes, maxLines: 4);
        if (t != null) await ref.read(updateSessionProvider)(s.copyWith(notes: t.trim()));
      default:
        final kcal = ref.read(reestimateKcalProvider)(s);
        await ref.read(updateSessionProvider)(s.copyWith(kcalBurned: kcal, kcalManual: false));
    }
  }
}
