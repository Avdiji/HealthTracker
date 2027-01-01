import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/routes.dart';
import '../../../config/theme.dart';
import '../../../core/exercises/domain/exercise_entity.dart';
import '../../../core/exercises/state/exercise_provider.dart';
import '../../../core/sessions/domain/session_entity.dart';
import '../../../core/sessions/domain/set_log_entity.dart';
import '../../../core/settings/state/settings_provider.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/num_ext.dart';
import '../../../utils/formatters/units.dart';
import '../../common/widgets/widgets.dart';
import '../../exercises/exercise_picker_screen.dart';
import '../../session/widgets/set_sheet.dart';
import 'payload_field.dart';

typedef Payload = Map<String, dynamic>;

List<Payload> payloadList(Object? l) => [for (final e in l as List? ?? const []) (e as Map).cast<String, dynamic>()];

/// The library exercise a payload means, by id, then by name as when saving; else a new one without an id.
Exercise payloadExercise(Payload e, List<Exercise> library) {
  final name = '${e['name']}'.trim().toLowerCase();
  return library.where((x) => x.id == e['exercise_id']).firstOrNull ??
      library.where((x) => x.name.toLowerCase() == name).firstOrNull ??
      Exercise.fromJson(e);
}

/// Amounts that fit [t]; missing ones get the usual defaults, the others are dropped.
Payload _fit(Payload v, TrackingType t) {
  final reps = t == TrackingType.repsWeight || t == TrackingType.reps;
  return {
    ...v,
    'reps': reps ? v['reps'] ?? 10 : null,
    'weight_kg': t == TrackingType.repsWeight ? v['weight_kg'] : null,
    'duration_sec': switch (t) {
      TrackingType.time => v['duration_sec'] ?? 60,
      TrackingType.distance => v['duration_sec'],
      _ => null,
    },
    'distance': t == TrackingType.distance ? v['distance'] ?? 1.0 : null,
  };
}

SetLog _setLog(Payload s, Exercise e) => SetLog(
  exerciseId: e.id ?? 0,
  exerciseName: e.name,
  trackingType: e.trackingType,
  exerciseOrder: 0,
  setIndex: 0,
  weight: (s['weight_kg'] as num?)?.toDouble(),
  reps: (s['reps'] as num?)?.round(),
  durationSec: (s['duration_sec'] as num?)?.round(),
  distance: (s['distance'] as num?)?.toDouble(),
);

/// The fields of one part of a proposal; tapping one changes it. Only ever works on the copy under review, nothing
/// is stored here. Without [onChanged] it is read-only.
class PayloadFields extends ConsumerWidget {
  const PayloadFields({super.key, required this.fields, required this.value, this.onChanged});

  final List<PayloadField> fields;
  final Payload value;
  final ValueChanged<Payload>? onChanged;

  static bool _isEmpty(Object? v) => v == null || v == '' || v is List && v.isEmpty;

  void _set(String key, Object? v) => onChanged!({...value, key: v});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(unitsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final f in fields)
          if (onChanged != null || !_isEmpty(value[f.key]))
            ...switch (f.kind) {
              PayloadFieldKind.targets || PayloadFieldKind.loggedExercises => _exercises(context, ref, f, u),
              PayloadFieldKind.sets => _sets(context, ref, f, u),
              PayloadFieldKind.dateTime => _dateTime(context, f),
              _ => [_row(context, ref, f, u)],
            },
      ],
    );
  }

  // ---------------------------------------------------------------- single values

  Widget _row(BuildContext context, WidgetRef ref, PayloadField f, Units u) {
    final v = value[f.key];
    final n = v is num ? v.toDouble() : null;
    final (String text, String? unit) = switch (f.kind) {
      PayloadFieldKind.sessionName => (sessionName(Session.nameOf(value)), null),
      PayloadFieldKind.muscles => ((v as List? ?? const []).join(', '), null),
      PayloadFieldKind.choice => (f.values.contains(v) ? f.valueLabel!(v as String) : '', null),
      PayloadFieldKind.day => (v == null ? '' : DateFmt.dayKey(v), null),
      PayloadFieldKind.grams => (n?.roundTo(0.1).trim ?? '', l10n.unitG),
      PayloadFieldKind.energy => (n == null ? '' : u.fmtEnergy(n), u.e),
      PayloadFieldKind.weight => (n == null ? '' : u.fmtWeight(n), u.w),
      PayloadFieldKind.length => (n == null ? '' : u.fmtLength(n), u.l),
      PayloadFieldKind.duration => (n == null ? '' : formatDuration(n.round()), l10n.minSec),
      PayloadFieldKind.distance => (n?.trim ?? '', _exercise(ref).unitLabel),
      PayloadFieldKind.whole => (n?.trim ?? '', null),
      _ => ('${v ?? ''}', null),
    };
    return FieldRow(
      label: f.label,
      value: text.isEmpty ? '–' : text,
      unit: text.isEmpty ? null : unit,
      muted: text.isEmpty,
      onTap: onChanged == null ? null : () => _edit(context, ref, f, u),
    );
  }

  Exercise _exercise(WidgetRef ref) => payloadExercise(value, ref.watch(exercisesProvider).value ?? const <Exercise>[]);

  Future<void> _edit(BuildContext context, WidgetRef ref, PayloadField f, Units u) async {
    final v = value[f.key];
    switch (f.kind) {
      case PayloadFieldKind.text:
        final t = (await promptText(context, title: f.label, initial: '${v ?? ''}'))?.trim();
        if (t != null && t.isNotEmpty) _set(f.key, t);
      case PayloadFieldKind.note:
        final t = await promptText(context, title: f.label, initial: '${v ?? ''}', maxLines: 6);
        if (t != null) _set(f.key, t.trim());
      case PayloadFieldKind.sessionName:
        final t = await promptText(context, title: f.label, initial: v == Session.defaultName ? '' : '${v ?? ''}');
        // The default name stays language-independent.
        if (t != null) _set(f.key, t.trim().isEmpty ? Session.defaultName : t.trim());
      case PayloadFieldKind.muscles:
        final t = await promptText(
          context,
          title: f.label,
          initial: (v as List? ?? const []).join(', '),
          hint: l10n.muscleHint,
        );
        if (t == null) return;
        _set(f.key, [
          for (final m in t.split(','))
            if (m.trim().isNotEmpty) m.trim().toLowerCase(),
        ]);
      case PayloadFieldKind.choice:
        final t = await pickOne<String>(
          context,
          title: f.label,
          values: f.values,
          label: f.valueLabel!,
          selected: v as String?,
        );
        if (t != null) _choose(f.key, t);
      case PayloadFieldKind.day:
        final d = await _pickDay(context, v == null ? Days.today : Days.parse(v as String));
        if (d != null) _set(f.key, d.dayKey);
      case PayloadFieldKind.time:
        final t = await _pickTime(context, v == null ? TimeOfDay.now() : _time(v as String));
        if (t != null) _set(f.key, DateTime(2000, 1, 1, t.hour, t.minute).hhmm);
      case PayloadFieldKind.swap:
        await _swap(context);
      default:
        await _editNumber(context, ref, f, u);
    }
  }

  Future<void> _editNumber(BuildContext context, WidgetRef ref, PayloadField f, Units u) async {
    final (double Function(double) out, double Function(double) back, String? unit) = switch (f.kind) {
      PayloadFieldKind.energy => (u.energyOut, u.energyIn, u.e),
      PayloadFieldKind.weight => (u.weightOut, u.weightIn, u.w),
      PayloadFieldKind.length => (u.lengthOut, u.lengthIn, u.l),
      PayloadFieldKind.grams => (_same, _same, l10n.unitG),
      PayloadFieldKind.duration => (_same, _same, l10n.secUnit),
      PayloadFieldKind.distance => (_same, _same, null),
      _ => (_same, _same, null),
    };
    final whole = const {PayloadFieldKind.whole, PayloadFieldKind.duration, PayloadFieldKind.energy}.contains(f.kind);
    final now = (value[f.key] as num?)?.toDouble();
    final shown = now == null ? null : out(now).roundTo(whole ? 1 : 0.1);
    final answer = await promptOptionalNumber(context, title: f.label, initial: shown, unit: unit, decimal: !whole);
    // Nothing changes when the rounded value is confirmed as it was.
    if (answer == null || answer.$1 == shown) return;
    final n = answer.$1;
    if (n == null) {
      if (f.optional) _set(f.key, null);
      return;
    }
    if (f.scalesMacros) {
      if (n <= 0) return;
      final by = now == null || now <= 0 ? 1.0 : n / now;
      onChanged!({
        ...value,
        for (final k in PayloadSpecs.macroKeys)
          if (value[k] is num) k: (value[k] as num) * by,
        f.key: n,
      });
      return;
    }
    final isInt = f.kind == PayloadFieldKind.whole || f.kind == PayloadFieldKind.duration;
    _set(f.key, isInt ? back(n).round() : back(n));
  }

  static double _same(double v) => v;

  /// Another way to track an exercise needs other amounts.
  void _choose(String key, String v) {
    final next = {...value, key: v};
    if (key != 'tracking_type' || !value.containsKey('sets')) return onChanged!(next);
    onChanged!(_fitAll(next, TrackingType.values.byName(v)));
  }

  static Payload _fitAll(Payload e, TrackingType t) => e['sets'] is List
      ? {
          ...e,
          'sets': [for (final s in payloadList(e['sets'])) _fit(s, t)],
        }
      : _fit(e, t);

  Future<void> _swap(BuildContext context) async {
    final e = await Routes.push<Exercise>(context, ExercisePickerScreen(title: l10n.swapExercise));
    if (e != null) onChanged!(_fitAll({...value, ..._reference(e)}, e.trackingType));
  }

  static Payload _reference(Exercise e) => {'exercise_id': e.id, ...e.toJson()..remove('id'), 'notes': e.notes};

  // ---------------------------------------------------------------- day and time

  List<Widget> _dateTime(BuildContext context, PayloadField f) {
    final at = DateTime.parse(value[f.key] as String);
    void set(DateTime d) => _set(f.key, d.toIso8601String());
    return [
      FieldRow(
        label: f.label,
        value: DateFmt.dayLong(at),
        onTap: onChanged == null
            ? null
            : () async {
                final d = await _pickDay(context, at);
                if (d != null) set(DateTime(d.year, d.month, d.day, at.hour, at.minute));
              },
      ),
      FieldRow(
        label: l10n.fieldTime,
        value: DateFmt.time(at),
        onTap: onChanged == null
            ? null
            : () async {
                final t = await _pickTime(context, TimeOfDay.fromDateTime(at));
                if (t != null) set(DateTime(at.year, at.month, at.day, t.hour, t.minute));
              },
      ),
    ];
  }

  static TimeOfDay _time(String s) =>
      TimeOfDay(hour: int.parse(s.substring(0, 2)), minute: int.parse(s.substring(3, 5)));

  static Future<TimeOfDay?> _pickTime(BuildContext context, TimeOfDay t) =>
      showTimePicker(context: context, initialTime: t);

  /// Up to today, or the proposed day when that is later.
  static Future<DateTime?> _pickDay(BuildContext context, DateTime d) {
    final first = DateTime(2020), today = Days.today;
    return showDatePicker(
      context: context,
      initialDate: d.dateOnly,
      firstDate: d.isBefore(first) ? d.dateOnly : first,
      lastDate: d.isAfter(today) ? d.dateOnly : today,
    );
  }

  // ---------------------------------------------------------------- exercises and sets

  List<Widget> _exercises(BuildContext context, WidgetRef ref, PayloadField f, Units u) {
    final c = context.c;
    final library = ref.watch(exercisesProvider).value ?? const <Exercise>[];
    final list = payloadList(value[f.key]);
    final logged = f.kind == PayloadFieldKind.loggedExercises;
    final editable = onChanged != null;
    void put(List<Payload> l) => _set(f.key, l);

    String subtitle(Payload e, Exercise x) => [
      if (logged)
        for (final s in payloadList(e['sets'])) _label(s, x, u)
      else
        _target(e, x, u),
      if (x.id == null) l10n.newExerciseInline,
    ].join(' · ');

    Widget row(int i) {
      final x = payloadExercise(list[i], library);
      return ListRow(
        key: ValueKey('$i-${list[i]['name']}'),
        topBorder: i == 0,
        leading: editable && list.length > 1
            ? ReorderableDragStartListener(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text('⋮⋮', style: AppText.small(c)),
                ),
              )
            : null,
        title: x.name,
        subtitle: subtitle(list[i], x),
        onTap: editable
            ? () => Routes.push<void>(
                context,
                PayloadEditorScreen(
                  value: {...list[i], 'tracking_type': x.trackingType.name},
                  fields: (v, library) {
                    final x = payloadExercise(v, library);
                    return logged
                        ? PayloadSpecs.logged(isNew: x.id == null)
                        : PayloadSpecs.target(x.trackingType, isNew: x.id == null);
                  },
                  onChanged: (v) => put([...list]..[i] = v),
                ),
              )
            : null,
        onDelete: editable ? () => put([...list]..removeAt(i)) : null,
      );
    }

    return [
      SectionLabel(f.label),
      const SizedBox(height: 6),
      ReorderableListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        proxyDecorator: (child, _, _) => Material(color: c.bg, child: child),
        onReorderItem: (from, to) {
          final l = [...list];
          l.insert(math.min(to, l.length - 1), l.removeAt(from));
          put(l);
        },
        children: [for (var i = 0; i < list.length; i++) row(i)],
      ),
      if (editable)
        AddRow(
          l10n.addExercise,
          topBorder: list.isEmpty,
          onTap: () async {
            final e = await Routes.push<Exercise>(context, const ExercisePickerScreen());
            if (e == null) return;
            final amounts = _fit(const {}, e.trackingType);
            put([
              ...list,
              logged
                  ? {
                      ..._reference(e),
                      'sets': [amounts],
                    }
                  : {..._reference(e), ...amounts, 'sets': 3},
            ]);
          },
        ),
    ];
  }

  List<Widget> _sets(BuildContext context, WidgetRef ref, PayloadField f, Units u) {
    final x = _exercise(ref);
    final sets = payloadList(value[f.key]);
    void put(List<Payload> l) => _set(f.key, l);
    return [
      SectionLabel(f.label),
      for (final (i, s) in sets.indexed)
        ListRow(
          topBorder: i == 0,
          title: l10n.setNumber('${i + 1}'),
          trailing: Text(_label(s, x, u), style: AppText.body(context.c)),
          onTap: () => showCalmSheet<void>(
            context,
            builder: (_) => SetSheet(
              exercise: x,
              number: i + 1,
              set: _setLog(s, x),
              onSave: (n) => put([...sets]..[i] = n.toJson()),
            ),
          ),
          onDelete: () => put([...sets]..removeAt(i)),
        ),
      AddRow(
        l10n.addSet,
        topBorder: sets.isEmpty,
        onTap: () => put([
          ...sets,
          sets.isEmpty ? _fit(const {}, x.trackingType) : {...sets.last},
        ]),
      ),
    ];
  }

  static String _label(Payload s, Exercise x, Units u) =>
      _setLog(s, x).label(w: u.fmtWeight, unit: u.w, distanceUnit: x.unitLabel);

  /// "3 × 5 · 100 kg"
  static String _target(Payload e, Exercise x, Units u) => [
    '${e['sets'] ?? 3} × ${switch (x.trackingType) {
      TrackingType.time => e['duration_sec'] is num ? formatDuration((e['duration_sec'] as num).round()) : '–',
      TrackingType.distance => e['distance'] is num ? l10n.valueWithUnit((e['distance'] as num).trim, x.unitLabel) : '–',
      _ => '${e['reps'] ?? '–'}',
    }}',
    if (e['weight_kg'] is num) u.weightWithUnit((e['weight_kg'] as num).toDouble()),
  ].join(' · ');
}

/// One item of a proposal on its own page. Every change goes to [onChanged] right away, as part of the copy under
/// review; going back keeps it.
class PayloadEditorScreen extends ConsumerStatefulWidget {
  const PayloadEditorScreen({super.key, required this.value, required this.fields, required this.onChanged});

  final Payload value;

  /// The fields for the current values: what an exercise asks for depends on how it is tracked.
  final List<PayloadField> Function(Payload value, List<Exercise> library) fields;
  final ValueChanged<Payload> onChanged;

  @override
  ConsumerState<PayloadEditorScreen> createState() => _PayloadEditorScreenState();
}

class _PayloadEditorScreenState extends ConsumerState<PayloadEditorScreen> {
  late Payload _value = widget.value;

  @override
  Widget build(BuildContext context) => CalmScaffold(
    scroll: true,
    top: TopRow(
      left: BackLink(l10n.back),
      right: Text(l10n.fromAiInline, style: AppText.tiny(context.c).copyWith(color: context.c.warn)),
    ),
    bottom: PillButton(l10n.done, onPressed: () => Navigator.pop(context)),
    children: [
      const SizedBox(height: 22),
      PayloadFields(
        fields: widget.fields(_value, ref.watch(exercisesProvider).value ?? const []),
        value: _value,
        onChanged: (v) {
          setState(() => _value = v);
          widget.onChanged(v);
        },
      ),
    ],
  );
}
