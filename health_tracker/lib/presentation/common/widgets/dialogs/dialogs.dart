import 'package:flutter/material.dart';

import '../../../../config/theme.dart';
import '../../../../utils/extensions/num_ext.dart';
import '../input/controls.dart';
import '../lists.dart';

/// Confirmation dialog; resolves to true when confirmed.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  String? message,
  String confirmLabel = 'OK',
  bool destructive = false,
}) async {
  final c = context.c;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title, style: AppText.heading(c)),
      content: message == null ? null : Text(message, style: AppText.small(c)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text('Cancel', style: TextStyle(color: c.mute)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            confirmLabel,
            style: TextStyle(color: destructive ? c.warn : c.accent, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Asks for one number. Returns null when cancelled.
Future<double?> promptNumber(
  BuildContext context, {
  required String title,
  double? initial,
  String? unit,
  bool decimal = true,
}) async {
  final ctrl = TextEditingController(text: initial == null ? '' : initial.trim);
  final c = context.c;
  final v = await showDialog<double>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title, style: AppText.heading(c)),
      content: FieldInput(
        label: unit ?? '',
        controller: ctrl,
        number: true,
        decimal: decimal,
        autofocus: true,
        unit: unit,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => Navigator.pop(ctx, parseNum(ctrl.text)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text('Cancel', style: TextStyle(color: c.mute)),
        ),
        TextButton(onPressed: () => Navigator.pop(ctx, parseNum(ctrl.text)), child: const Text('OK')),
      ],
    ),
  );
  ctrl.dispose();
  return v;
}

/// Asks for a line of text. Returns null when cancelled.
Future<String?> promptText(
  BuildContext context, {
  required String title,
  String initial = '',
  String? hint,
  int maxLines = 1,
}) async {
  final ctrl = TextEditingController(text: initial);
  final c = context.c;
  final v = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title, style: AppText.heading(c)),
      content: FieldInput(
        label: hint ?? '',
        controller: ctrl,
        autofocus: true,
        maxLines: maxLines,
        onSubmitted: maxLines == 1 ? (_) => Navigator.pop(ctx, ctrl.text) : null,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text('Cancel', style: TextStyle(color: c.mute)),
        ),
        TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('OK')),
      ],
    ),
  );
  ctrl.dispose();
  return v;
}

/// Bottom sheet in the app's style.
Future<T?> showCalmSheet<T>(BuildContext context, {required WidgetBuilder builder}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (ctx) =>
      Padding(padding: EdgeInsets.fromLTRB(28, 0, 28, MediaQuery.of(ctx).viewInsets.bottom + 16), child: builder(ctx)),
);

/// Picks one value from a list in a sheet.
Future<T?> pickOne<T>(
  BuildContext context, {
  required String title,
  required List<T> values,
  required String Function(T) label,
  String? Function(T)? subtitle,
  T? selected,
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
