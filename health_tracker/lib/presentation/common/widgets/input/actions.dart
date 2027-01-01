import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../config/theme.dart';
import '../layout.dart';
import '../lists.dart';
import 'controls.dart';

/// The one way to delete something: a red bin. On a screen or sheet it sits at the top right, in a list at the end
/// of the row (`ListRow.onDelete`). Pair it with `confirmDelete`.
class DeleteButton extends StatelessWidget {
  const DeleteButton(this.label, {super.key, required this.onTap});

  /// Read by screen readers and shown on long press: "Delete workout".
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 30,
        child: Align(
          alignment: Alignment.centerRight,
          child: Icon(CupertinoIcons.trash, size: 19, color: context.c.warn),
        ),
      ),
    ),
  );
}

/// Warn-coloured text link at the end of a screen, for a destructive action that is not a deletion ("Disconnect").
class DangerLink extends StatelessWidget {
  const DangerLink(this.label, {super.key, required this.onTap, this.top = 30});
  final String label;
  final VoidCallback onTap;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Align(
      alignment: Alignment.centerLeft,
      child: TextLink(label, size: 13, color: context.c.warn, onTap: onTap),
    ),
  );
}

/// Accent action on the right of a [ListRow] ("Start", "Log"), with its own tap target next to the row's.
class RowAction extends StatelessWidget {
  const RowAction(this.label, {super.key, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 0, 10),
      child: Text(label, style: AppText.link(context.c).copyWith(fontSize: 13)),
    ),
  );
}

/// "＋ Add exercise": the last row of a list that can grow.
class AddRow extends StatelessWidget {
  const AddRow(this.label, {super.key, required this.onTap, this.topBorder = false});
  final String label;
  final VoidCallback onTap;
  final bool topBorder;

  @override
  Widget build(BuildContext context) => ListRow(
    title: '＋ $label',
    titleWidget: Text('＋ $label', style: TextStyle(fontSize: 15, color: context.c.accent)),
    topBorder: topBorder,
    onTap: onTap,
  );
}

/// Row with a switch on the right; tapping anywhere on it toggles.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.padding = const EdgeInsets.symmetric(vertical: 12),
  });
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => ListRow(
    title: title,
    subtitle: subtitle,
    padding: padding,
    trailing: CalmSwitch(value: value, onChanged: onChanged),
    onTap: () => onChanged(!value),
  );
}

/// One action of an [ActionBar]; greyed out without [onTap].
final class ActionBarItem {
  const ActionBarItem(this.symbol, this.label, this.onTap);
  final String symbol;
  final String label;
  final VoidCallback? onTap;
}

/// Round secondary actions side by side: "▥ Barcode · ◎ Ask AI · ＋ New entry". With [vertical] they are below each
/// other, with the label next to the circle. The labels stay quiet, the symbols carry the color.
class ActionBar extends StatelessWidget {
  const ActionBar(this.items, {super.key, this.top = 0, this.vertical = false});
  final List<ActionBarItem> items;
  final double top;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final muted = Color.lerp(c.mute, c.bg, 0.6)!;
    Widget button(ActionBarItem a) => StepButton(a.symbol, onTap: a.onTap, color: a.onTap == null ? muted : c.accent);
    TextStyle label(ActionBarItem a) => a.onTap == null ? AppText.hint(c).copyWith(color: muted) : AppText.hint(c);
    Widget tappable(ActionBarItem a, Widget child) =>
        GestureDetector(behavior: HitTestBehavior.opaque, onTap: a.onTap, child: child);
    if (vertical) {
      return Padding(
        padding: EdgeInsets.only(top: top),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            for (final a in items)
              tappable(
                a,
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    button(a),
                    const SizedBox(width: 12),
                    Flexible(child: Text(a.label, style: label(a))),
                  ],
                ),
              ),
          ],
        ),
      );
    }
    return Container(
      margin: EdgeInsets.only(top: top),
      padding: const EdgeInsets.only(top: 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final a in items)
            Expanded(
              child: tappable(
                a,
                Column(
                  children: [
                    button(a),
                    const SizedBox(height: 6),
                    Text(a.label, textAlign: TextAlign.center, style: label(a)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "‹" / "›" to move to the previous or next item; greyed out without [onTap].
class ArrowButton extends StatelessWidget {
  const ArrowButton(this.symbol, {super.key, required this.onTap, this.fontSize = 24});
  final String symbol;
  final VoidCallback? onTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: SizedBox(
      width: 40,
      height: 40,
      child: Center(
        child: Text(
          symbol,
          style: TextStyle(fontSize: fontSize, height: 1, color: onTap == null ? context.c.line : context.c.mute),
        ),
      ),
    ),
  );
}
