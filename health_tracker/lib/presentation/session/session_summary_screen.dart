import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/sessions/domain/session_entity.dart';
import '../../core/sessions/state/session_history_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/extensions/num_ext.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';
import 'log_editor_screen.dart';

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
            left: justFinished ? CloseLink(onTap: () => Navigator.pop(context)) : BackLink(l10n.back),
            right: Row(
              children: [
                TextLink(l10n.edit, size: 13, onTap: () => Routes.push(context, LogEditorScreen.edit(s))),
                const SizedBox(width: 18),
                TextLink('···', size: 16, onTap: () => _more(context, ref, s)),
                DeleteButton(
                  l10n.deleteLoggedWorkout,
                  onTap: () async {
                    if (!await confirmDelete(context, s.displayName, message: l10n.itsSetsDeleted)) return;
                    await ref.read(deleteSessionProvider)(s.id!);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
          bottom: justFinished ? PillButton(l10n.done, onPressed: () => Navigator.pop(context)) : null,
          children: _body(context, ref, s, u),
        );
      },
    );
  }

  List<Widget> _body(BuildContext context, WidgetRef ref, Session s, Units u) {
    final c = context.c;
    return [
      if (justFinished) ScreenTitle(l10n.workoutDone, top: 34) else ScreenTitle(s.displayName, top: 34),
      SubText('${justFinished ? '${s.displayName} · ' : ''}${DateFmt.dayLong(s.startedAt)}'),
      StatsRow(top: 26, [
        ('${s.sets.length}', l10n.setsInline(s.sets.length)),
        if (s.volume > 0) (u.weightOut(s.volume).grouped, l10n.unitVolume(u.w)),
        ('${s.prCount}', l10n.prsInline(s.prCount)),
      ]),
      FieldRow(
        top: 18,
        label: s.kcalManual ? l10n.burnedByYou : l10n.burnedFromSets,
        value: s.kcalBurned == null ? '–' : u.fmtEnergy(s.kcalBurned!),
        unit: u.e,
        onTap: () async {
          final v = await promptNumber(
            context,
            title: l10n.burned,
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
      if (s.sets.isEmpty) EmptyState(l10n.noSetsLogged),
      if (s.notes.isNotEmpty) ...[SectionLabel(l10n.notes), SubText(s.notes, top: 8)],
    ];
  }

  Future<void> _more(BuildContext context, WidgetRef ref, Session s) async {
    final a = await pickOne<String>(
      context,
      title: s.displayName,
      values: const ['rename', 'notes', 'kcal'],
      label: (a) => switch (a) {
        'rename' => l10n.rename,
        'notes' => l10n.editNotes,
        _ => l10n.reestimate,
      },
    );
    if (!context.mounted || a == null) return;
    switch (a) {
      case 'rename':
        final t = await promptText(context, title: l10n.name, initial: s.displayName);
        if (t != null && t.trim().isNotEmpty) await ref.read(updateSessionProvider)(s.copyWith(name: t.trim()));
      case 'notes':
        final t = await promptText(context, title: l10n.notes, initial: s.notes, maxLines: 4);
        if (t != null) await ref.read(updateSessionProvider)(s.copyWith(notes: t.trim()));
      default:
        final kcal = ref.read(reestimateKcalProvider)(s);
        await ref.read(updateSessionProvider)(s.copyWith(kcalBurned: kcal, kcalManual: false));
    }
  }
}
