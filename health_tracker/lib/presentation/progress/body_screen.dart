import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/body/domain/body_entry_entity.dart';
import '../../core/body/domain/body_usecases.dart';
import '../../core/body/state/body_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/extensions/num_ext.dart';
import '../common/widgets/widgets.dart';

/// Weight trend (raw dots + 7-day average) and measurements (F-PR-03).
class BodyScreen extends ConsumerStatefulWidget {
  const BodyScreen({super.key});

  @override
  ConsumerState<BodyScreen> createState() => _BodyScreenState();
}

class _BodyScreenState extends ConsumerState<BodyScreen> {
  Measure _m = Measure.weight;
  int _days = 90;

  @override
  Widget build(BuildContext context) {
    final u = ref.watch(unitsProvider);
    final all = ref.watch(bodyEntriesProvider).value ?? const <BodyEntry>[];
    final from = Days.today.addDays(-_days + 1);
    final inRange = all.where((e) => !e.day.isBefore(from) && e.value(_m) != null).toList();
    final isWeight = _m == Measure.weight;
    double out(double v) => isWeight ? u.weightOut(v) : u.lengthOut(v);
    final unit = isWeight ? u.w : u.l;
    final avg = isWeight ? movingAverage(inRange) : null;
    final last = inRange.isEmpty ? null : inRange.last.value(_m);
    final change = inRange.length < 2 ? null : inRange.last.value(_m)! - inRange.first.value(_m)!;
    return CalmScaffold(
      scroll: true,
      top: TopRow(
        left: const BackLink('Me'),
        right: TextLink('＋ Log', size: 13, onTap: () => _log(context)),
      ),
      bottom: PillButton(
        isWeight ? 'Log weight' : 'Log ${_m.label.toLowerCase()}',
        onPressed: () => _log(context, only: _m),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 26),
          child: Seg<Measure>(
            values: Measure.values,
            selected: _m,
            label: (m) => m.label,
            onChanged: (m) => setState(() => _m = m),
          ),
        ),
        HeroNumber(last == null ? '–' : out(last).roundTo(0.1).trim, unit: unit, top: 26),
        HeroLabel(['latest'], right: [if (change != null) '${out(change).signed(1)} $unit in ${_days}d']),
        if (inRange.length >= 2)
          ThinLineChart(
            line: isWeight
                ? [for (final a in avg!) a == null ? null : out(a)]
                : [for (final e in inRange) out(e.value(_m)!)],
            dots: isWeight ? [for (final e in inRange) out(e.weight!)] : null,
            xLabels: [DateFmt.dayMonth(inRange.first.day), DateFmt.dayMonth(inRange.last.day)],
          )
        else
          const EmptyState('Log at least two entries to see a trend.'),
        if (isWeight && inRange.length >= 2)
          ChartLegend([
            (ChartLegend.bar(context.c.accent), '7-day average'),
            (ChartLegend.square(context.c.accent, opacity: 0.4, round: true), 'weigh-ins'),
          ]),
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Seg<int>(
            values: const [30, 90, 365],
            selected: _days,
            label: (d) => d == 365 ? '1Y' : '${d ~/ 30}M',
            onChanged: (d) => setState(() => _days = d),
          ),
        ),
        const SectionLabel('Entries'),
        Hairlines(
          top: 6,
          children: [
            for (final e in all.reversed.take(30))
              ListRow(
                title: DateFmt.dayLong(e.day),
                subtitle: [
                  for (final m in Measure.values)
                    if (e.value(m) != null)
                      '${m.label.toLowerCase()} ${(m == Measure.weight ? u.weightOut(e.value(m)!) : u.lengthOut(e.value(m)!)).roundTo(0.1).trim}',
                  if (e.source != 'manual') 'from ${e.source}',
                ].join(' · '),
                menu: true,
                onTap: () async {
                  final day = DateFmt.dayLong(e.day);
                  final a = await pickOne<String>(
                    context,
                    title: day,
                    values: const ['delete'],
                    danger: 'delete',
                    label: (_) => 'Delete entry',
                  );
                  if (a == null || !context.mounted) return;
                  if (await confirmDelete(context, 'entry of $day')) await ref.read(deleteBodyEntryProvider)(e.id!);
                },
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _log(BuildContext context, {Measure? only}) async {
    final u = ref.read(unitsProvider);
    final m = only ?? await pickOne<Measure>(context, title: 'Log', values: Measure.values, label: (m) => m.label);
    if (m == null || !context.mounted) return;
    final isW = m == Measure.weight;
    final v = await promptNumber(context, title: '${m.label} today', unit: isW ? u.w : u.l);
    if (v == null || v <= 0) return;
    final x = isW ? u.weightIn(v) : u.lengthIn(v);
    try {
      await ref.read(logBodyEntryProvider)(
        BodyEntry(
          day: Days.today,
          weight: m == Measure.weight ? x : null,
          waist: m == Measure.waist ? x : null,
          chest: m == Measure.chest ? x : null,
          arm: m == Measure.arm ? x : null,
          hips: m == Measure.hips ? x : null,
        ),
      );
    } catch (e) {
      if (context.mounted) context.toast(ExceptionMapper.message(e));
    }
  }
}
