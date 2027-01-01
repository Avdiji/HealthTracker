import 'package:flutter/material.dart';

import '../../../../config/theme.dart';
import '../../../../l10n/l10n.dart';
import '../../../../utils/extensions/num_ext.dart';
import '../input/controls.dart';
import '../lists.dart';

/// Confirmation sheet; resolves to true when confirmed.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  String? message,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final ok = await showCalmSheet<bool>(
    context,
    builder: (ctx) {
      final c = ctx.c;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppText.heading(c)),
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(message, style: AppText.small(c)),
            ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinePill(cancelLabel ?? l10n.cancel, height: 46, onPressed: () => Navigator.pop(ctx, false)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PillButton(
                  confirmLabel ?? l10n.ok,
                  height: 46,
                  color: destructive ? c.warn : null,
                  onPressed: () => Navigator.pop(ctx, true),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
  return ok ?? false;
}

/// The one question before anything is deleted: "Delete Push day?". Resolves to true when confirmed. When it isn't
/// about deleting, pass the whole question as [title] and the [verb] for the button.
Future<bool> confirmDelete(BuildContext context, String what, {String? message, String? title, String? verb}) =>
    confirm(
      context,
      title: title ?? l10n.deleteQuestion(what),
      message: message,
      confirmLabel: verb ?? l10n.delete,
      destructive: true,
    );

/// Asks for one number in a sheet. Returns null when cancelled.
Future<double?> promptNumber(
  BuildContext context, {
  required String title,
  double? initial,
  String? unit,
  bool decimal = true,
}) async => (await promptOptionalNumber(context, title: title, initial: initial, unit: unit, decimal: decimal))?.$1;

/// The same for a value that may be cleared: null when cancelled, `(null,)` when left empty.
Future<(double?,)?> promptOptionalNumber(
  BuildContext context, {
  required String title,
  double? initial,
  String? unit,
  bool decimal = true,
}) async {
  final v = await showCalmSheet<String>(
    context,
    builder: (_) => _PromptSheet(
      title: title,
      initial: initial == null ? '' : initial.trim,
      label: unit ?? '',
      unit: unit,
      number: true,
      decimal: decimal,
    ),
  );
  return v == null ? null : (parseNum(v, whole: !decimal),);
}

/// Asks for a line of text in a sheet. Returns null when cancelled. [dictation] is for requests to the AI.
Future<String?> promptText(
  BuildContext context, {
  required String title,
  String initial = '',
  String? hint,
  int maxLines = 1,
  bool dictation = false,
}) => showCalmSheet<String>(
  context,
  builder: (_) =>
      _PromptSheet(title: title, initial: initial, label: hint ?? '', maxLines: maxLines, dictation: dictation),
);

/// One input with a Done button; owns its controller so it outlives the closing animation.
class _PromptSheet extends StatefulWidget {
  const _PromptSheet({
    required this.title,
    required this.initial,
    required this.label,
    this.unit,
    this.number = false,
    this.decimal = true,
    this.maxLines = 1,
    this.dictation = false,
  });

  final String title;
  final String initial;
  final String label;
  final String? unit;
  final bool number;
  final bool decimal;
  final int maxLines;
  final bool dictation;

  @override
  State<_PromptSheet> createState() => _PromptSheetState();
}

class _PromptSheetState extends State<_PromptSheet> {
  late final _ctrl = TextEditingController(text: widget.initial)
    ..selection = TextSelection(baseOffset: 0, extentOffset: widget.initial.length);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _done() => Navigator.pop(context, _ctrl.text);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(widget.title, style: AppText.heading(context.c)),
      const SizedBox(height: 8),
      FieldInput(
        label: widget.label,
        controller: _ctrl,
        autofocus: true,
        number: widget.number,
        decimal: widget.decimal,
        unit: widget.unit,
        maxLines: widget.maxLines,
        dictation: widget.dictation,
        textInputAction: widget.maxLines == 1 ? TextInputAction.done : null,
        onSubmitted: widget.maxLines == 1 ? (_) => _done() : null,
      ),
      const SizedBox(height: 24),
      PillButton(l10n.done, height: 46, onPressed: _done),
    ],
  );
}

/// Bottom sheet in the app's style.
Future<T?> showCalmSheet<T>(BuildContext context, {required WidgetBuilder builder}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (ctx) =>
      Padding(padding: EdgeInsets.fromLTRB(28, 0, 28, MediaQuery.of(ctx).viewInsets.bottom + 16), child: builder(ctx)),
);

/// Picks one value from a list in a sheet. In an action menu the [danger] value (discard) is warn-coloured and goes last.
Future<T?> pickOne<T>(
  BuildContext context, {
  required String title,
  required List<T> values,
  required String Function(T) label,
  String? Function(T)? subtitle,
  T? selected,
  T? danger,
}) => showCalmSheet<T>(
  context,
  builder: (ctx) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: AppText.heading(ctx.c)),
        const SizedBox(height: 12),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: [
              Hairlines(
                children: [
                  for (final v in values)
                    ListRow(
                      title: label(v),
                      subtitle: subtitle?.call(v),
                      trailingText: v == selected ? '✓' : null,
                      trailingAccent: true,
                      danger: danger != null && v == danger,
                      onTap: () => Navigator.pop(ctx, v),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  ),
);
