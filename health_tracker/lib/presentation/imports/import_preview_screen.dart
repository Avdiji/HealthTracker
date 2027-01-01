import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/approvals/domain/proposal_payloads.dart';
import '../../core/body/domain/body_entry_entity.dart';
import '../../core/exercises/domain/exercise_entity.dart';
import '../../core/imports/domain/import_kind.dart';
import '../../core/imports/state/import_provider.dart';
import '../../core/sessions/domain/session_entity.dart';
import '../../l10n/proposal_text.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/num_ext.dart';
import '../common/widgets/widgets.dart';

/// Preview of a parsed file before it is saved (F-IM-03). Nothing is written before "Import".
class ImportPreviewScreen extends ConsumerStatefulWidget {
  const ImportPreviewScreen({super.key, required this.source, required this.parsed});
  final ImportSource source;
  final ParsedImport parsed;

  @override
  ConsumerState<ImportPreviewScreen> createState() => _ImportPreviewScreenState();
}

class _ImportPreviewScreenState extends ConsumerState<ImportPreviewScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final p = widget.parsed;
    final (title, summary) = ProposalPayloads.describe(p.kind, p.payload);
    final lines = _lines(p);
    return CalmScaffold(
      scroll: true,
      top: const TopRow(left: CloseLink()),
      bottom: PillButton(
        l10n.importVerb,
        busy: _busy,
        onPressed: () async {
          setState(() => _busy = true);
          try {
            final result = await ref.read(commitImportProvider)(p, fileName: widget.source.name);
            if (context.mounted) {
              context.toast(commitMessage(result));
              Navigator.pop(context);
            }
          } catch (e) {
            if (context.mounted) context.toast(ExceptionMapper.message(e));
            setState(() => _busy = false);
          }
        },
      ),
      children: [
        ScreenTitle(title, size: 24),
        SubText('${p.label} · ${widget.source.name}'),
        SubText(summary, top: 6),
        for (final w in p.warningTexts)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(w, style: AppText.small(c).copyWith(color: c.warn)),
          ),
        Hairlines(
          top: 20,
          children: [for (final (t, s) in lines.take(200)) ListRow(title: t, subtitle: s)],
        ),
        if (lines.length > 200) SubText(l10n.andMore(lines.length - 200), top: 10),
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Text(l10n.unknownExercises, style: AppText.tiny(c)),
        ),
      ],
    );
  }

  List<(String, String)> _lines(ParsedImport p) {
    List<Map<String, dynamic>> l(Object? x) => [
      for (final e in (x as List? ?? const [])) (e as Map).cast<String, dynamic>(),
    ];
    final d = p.payload;
    return switch (d) {
      {'plans': final List<dynamic> s} => [for (final x in l(s)) (planLabel(x), planText(x))],
      {'sessions': final List<dynamic> s} => [
        for (final x in l(s))
          (
            '${DateFmt.dayKey(x['started_at'])} · ${sessionName(Session.nameOf(x))}',
            l(x['exercises']).map((e) => '${e['name']} ${(e['sets'] as List).length}×').join(', '),
          ),
      ],
      {'entries': final List<dynamic> e} => [
        for (final x in l(e))
          (
            DateFmt.dayKey(x['date']),
            [
              if (x['weight_kg'] is num) l10n.kgValue((x['weight_kg'] as num).trim),
              for (final m in Measure.values.skip(1))
                if (x['${m.name}_cm'] is num)
                  '${l10n.measureInline(m.name)} ${l10n.cmValue((x['${m.name}_cm'] as num).trim)}',
            ].join(' · '),
          ),
      ],

      {'exercises': final List<dynamic> e} => [
        for (final x in l(e))
          (
            x['name'] as String,
            x['sets'] is int
                ? l10n.setsCount(x['sets'] as int)
                : TrackingType.values.asNameMap()[x['tracking_type']]?.label ?? '',
          ),
      ],
      {'ingredients': final List<dynamic> i} => [
        for (final x in l(i)) (x['name'] as String, l10n.gramsValue('${x['grams']}')),
      ],
      {'items': final List<dynamic> i} => [
        for (final x in l(i)) (x['name'] as String, l10n.gramsValue('${x['grams']}')),
      ],
      _ => const [],
    };
  }
}
