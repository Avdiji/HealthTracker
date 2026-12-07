import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/approvals/domain/proposal_payloads.dart';
import '../../core/imports/domain/import_kind.dart';
import '../../core/imports/state/import_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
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
        'Import',
        busy: _busy,
        onPressed: () async {
          setState(() => _busy = true);
          try {
            final msg = await ref.read(commitImportProvider)(p, fileName: widget.source.name);
            if (context.mounted) {
              context.toast(msg);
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
        for (final w in p.warnings)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(w, style: AppText.small(c).copyWith(color: c.warn)),
          ),
        Hairlines(
          top: 20,
          children: [for (final (t, s) in lines.take(200)) ListRow(title: t, subtitle: s)],
        ),
        if (lines.length > 200) SubText('… and ${lines.length - 200} more', top: 10),
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Text(
            'Unknown exercises and foods are created; known ones are matched by name.',
            style: AppText.tiny(c),
          ),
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
      {'sessions': final List<dynamic> s} => [
        for (final x in l(s))
          (
            '${(x['started_at'] as String).substring(0, 10)} · ${x['name']}',
            l(x['exercises']).map((e) => '${e['name']} ${(e['sets'] as List).length}×').join(', '),
          ),
      ],
      {'entries': final List<dynamic> e} => [
        for (final x in l(e))
          (
            x['date'] as String,
            [
              for (final k in ['weight_kg', 'waist_cm', 'chest_cm', 'arm_cm', 'hips_cm'])
                if (x[k] != null) '$k ${x[k]}',
            ].join(' · '),
          ),
      ],
      {'days': final List<dynamic> days} => [
        for (final x in l(days)) ('Weekday ${x['weekday']}', '${x['workout'] ?? x['workout_id']}'),
      ],
      {'exercises': final List<dynamic> e} => [
        for (final x in l(e)) (x['name'] as String, '${x['sets'] is int ? '${x['sets']} sets' : x['tracking_type']}'),
      ],
      {'ingredients': final List<dynamic> i} => [for (final x in l(i)) (x['name'] as String, '${x['grams']} g')],
      {'items': final List<dynamic> i} => [for (final x in l(i)) (x['name'] as String, '${x['grams']} g')],
      _ => const [],
    };
  }
}
