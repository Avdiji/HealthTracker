import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../core/nutrition/state/daily_log_provider.dart';
import '../../core/saved_foods/domain/saved_food_entity.dart';
import '../../core/saved_foods/state/saved_food_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/num_ext.dart';
import '../common/widgets/widgets.dart';

/// What prefills an entry: a saved item, a scanned product or just a name.
final class EntryDraft {
  const EntryDraft({
    this.name = '',
    this.grams,
    this.macros,
    this.per100,
    this.note = '',
    this.barcode,
    this.savedId,
    this.source = LogSource.manual,
  });

  factory EntryDraft.fromSaved(SavedFood s) => EntryDraft(
    name: s.name,
    grams: s.grams,
    macros: s.macros,
    note: s.note,
    barcode: s.barcode,
    savedId: s.id,
    source: LogSource.saved,
  );

  final String name;
  final double? grams;

  /// Totals for [grams]; or give [per100] and they follow the amount.
  final Macros? macros;
  final Macros? per100;
  final String note;
  final String? barcode;
  final int? savedId;
  final LogSource source;
}

/// One thing eaten, with its own values (F-NU-01 / F-NU-06). With [logTo] it is logged ("Save for later" also keeps a
/// copy in the saved list) and pops `true`; without it, the screen creates or edits a saved item ([saved]).
class EntryScreen extends ConsumerStatefulWidget {
  const EntryScreen({super.key, required (Meal, DateTime) this.logTo, this.draft = const EntryDraft(), this.header})
    : saved = null;

  const EntryScreen.saved({super.key, this.saved, this.draft = const EntryDraft()}) : logTo = null, header = null;

  final (Meal, DateTime)? logTo;
  final SavedFood? saved;
  final EntryDraft draft;

  /// Optional line above the form (e.g. the scanned barcode).
  final Widget? header;

  @override
  ConsumerState<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends ConsumerState<EntryScreen> {
  late final EntryDraft _d = widget.saved == null ? widget.draft : EntryDraft.fromSaved(widget.saved!);
  late Meal _meal = widget.logTo?.$1 ?? Meal.snack;
  late bool _favorite = widget.saved?.favorite ?? false;
  bool _save = false;
  bool _busy = false;

  late final _name = TextEditingController(text: _d.name);
  late final _grams = TextEditingController(text: _d.grams?.trim ?? '');
  final _kcal = TextEditingController();
  final _p = TextEditingController();
  final _c = TextEditingController();
  final _f = TextEditingController();
  late final _note = TextEditingController(text: _d.note);

  /// Values per 100 g that the macros follow when the amount changes; null when the weight is unknown.
  Macros? _per100;

  bool get _logging => widget.logTo != null;

  @override
  void initState() {
    super.initState();
    _per100 =
        _d.per100 ??
        (_d.macros != null && _d.grams != null && _d.grams! > 0 ? _d.macros!.scale(100 / _d.grams!) : null);
    final m = _d.macros ?? (_per100 != null && _d.grams != null ? _per100!.scale(_d.grams! / 100) : null);
    if (m != null) WidgetsBinding.instance.addPostFrameCallback((_) => _fill(m));
  }

  @override
  void dispose() {
    for (final c in [_name, _grams, _kcal, _p, _c, _f, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(Macros m) {
    if (!mounted) return;
    final u = ref.read(unitsProvider);
    String v(double x) => x == 0 ? '' : double.parse(x.toStringAsFixed(1)).trim;
    _kcal.text = u.energyOut(m.kcal).round().toString();
    _p.text = v(m.protein);
    _c.text = v(m.carbs);
    _f.text = v(m.fat);
    setState(() {});
  }

  Macros get _macros {
    final u = ref.read(unitsProvider);
    return Macros(
      kcal: u.energyIn(parseNum(_kcal.text, whole: true) ?? 0),
      protein: parseNum(_p.text) ?? 0,
      carbs: parseNum(_c.text) ?? 0,
      fat: parseNum(_f.text) ?? 0,
    );
  }

  double? get _gramsValue {
    final g = parseNum(_grams.text);
    return g == null || g <= 0 ? null : g;
  }

  /// A new amount scales the values, when they are known per gram.
  void _onGrams(String _) {
    final g = _gramsValue;
    if (_per100 != null && g != null) _fill(_per100!.scale(g / 100));
    setState(() {});
  }

  /// Edited values become the new basis for scaling.
  void _onMacro(String _) {
    final g = _gramsValue;
    _per100 = g == null ? null : _macros.scale(100 / g);
    setState(() {});
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      if (_logging) {
        await ref.read(addEntryProvider)(
          name: _name.text,
          grams: _gramsValue,
          macros: _macros,
          note: _note.text,
          meal: _meal,
          day: widget.logTo!.$2,
          source: _d.source,
          save: _save,
          barcode: _d.barcode,
          savedId: _d.savedId,
        );
      } else {
        await ref.read(saveSavedFoodProvider)(
          SavedFood(
            id: widget.saved?.id,
            name: _name.text,
            grams: _gramsValue,
            macros: _macros,
            note: _note.text,
            barcode: widget.saved?.barcode ?? _d.barcode,
            source:
                widget.saved?.source ?? (_d.source == LogSource.scan ? SavedFoodSource.off : SavedFoodSource.manual),
            favorite: _favorite,
          ),
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
      setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final s = widget.saved!;
    if (await confirmDelete(context, s.name, message: l10n.entriesKeepValues)) {
      await ref.read(deleteSavedFoodProvider)(s.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = ref.watch(unitsProvider);
    final c = context.c;
    final kcal = parseNum(_kcal.text, whole: true);
    final editing = widget.saved?.id != null;
    return CalmScaffold(
      scroll: true,
      top: TopRow(
        left: const CloseLink(),
        center: Text(_logging ? l10n.newEntry : (editing ? l10n.savedItem : l10n.newSavedItem)),
        right: editing ? DeleteButton(l10n.deleteSavedItem, onTap: _delete) : const SizedBox(width: 12),
      ),
      bottom: PillButton(
        !_logging
            ? l10n.save
            : kcal == null
            ? l10n.addToMeal(_meal.name)
            : '${l10n.addToMealShort(_meal.name)} · ${kcal.grouped} ${u.e}',
        onPressed: _name.text.trim().isEmpty || (_logging && kcal == null) ? null : _submit,
        busy: _busy,
      ),
      children: [
        ?widget.header,
        if (_logging)
          Padding(
            padding: const EdgeInsets.only(top: 22),
            child: Seg<Meal>(
              values: Meal.values,
              selected: _meal,
              label: (m) => m.tab,
              onChanged: (m) => setState(() => _meal = m),
            ),
          ),
        const SizedBox(height: 18),
        FieldInput(
          label: l10n.name,
          controller: _name,
          hint: l10n.entryNameHint,
          autofocus: _d.name.isEmpty,
          onChanged: (_) => setState(() {}),
        ),
        FieldInput(label: l10n.amountOptional, controller: _grams, number: true, unit: l10n.unitG, onChanged: _onGrams),
        FieldInput(label: l10n.energy, controller: _kcal, number: true, decimal: false, unit: u.e, onChanged: _onMacro),
        FieldInput(label: l10n.protein, controller: _p, number: true, unit: l10n.unitG, onChanged: _onMacro),
        FieldInput(label: l10n.carbs, controller: _c, number: true, unit: l10n.unitG, onChanged: _onMacro),
        FieldInput(label: l10n.fatOptional, controller: _f, number: true, unit: l10n.unitG, onChanged: _onMacro),
        FieldInput(label: l10n.noteOptional, controller: _note, hint: l10n.noteHint, maxLines: 4),
        if (_logging && _d.savedId == null)
          SwitchRow(
            title: l10n.saveForLater,
            subtitle: l10n.saveForLaterSub,
            padding: const EdgeInsets.only(top: 18, bottom: 12),
            value: _save,
            onChanged: (v) => setState(() => _save = v),
          )
        else if (!_logging)
          SwitchRow(
            title: l10n.favorite,
            padding: const EdgeInsets.only(top: 18, bottom: 12),
            value: _favorite,
            onChanged: (v) => setState(() => _favorite = v),
          ),
        if (_logging)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(l10n.entryStandsAlone, style: AppText.tiny(c)),
          ),
      ],
    );
  }
}
