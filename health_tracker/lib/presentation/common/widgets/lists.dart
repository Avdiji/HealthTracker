import 'package:flutter/material.dart';

import '../../../config/theme.dart';

/// Hairline list row (`.li`): optional leading, title with a small subtitle, and a right value.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.below,
    this.trailing,
    this.trailingText,
    this.trailingAccent = false,
    this.onTap,
    this.muted = false,
    this.danger = false,
    this.menu = false,
    this.topBorder = false,
    this.padding = const EdgeInsets.symmetric(vertical: 12),
    this.titleWidget,
  });

  final Widget? leading;
  final String title;
  final Widget? titleWidget;
  final String? subtitle;

  /// Extra content under the subtitle, e.g. a split bar.
  final Widget? below;
  final Widget? trailing;

  /// Shortcut for a muted (or accent) text on the right.
  final String? trailingText;
  final bool trailingAccent;
  final VoidCallback? onTap;
  final bool muted;

  /// Warn-coloured title, for a destructive action.
  final bool danger;

  /// Shows "···": tapping the row opens its actions.
  final bool menu;
  final bool topBorder;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final line = BorderSide(color: c.line);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          border: Border(bottom: line, top: topBorder ? line : BorderSide.none),
        ),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  titleWidget ??
                      Text(title, style: TextStyle(fontSize: 15, color: danger ? c.warn : (muted ? c.mute : c.text))),
                  if (subtitle != null && subtitle!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(subtitle!, style: AppText.tiny(c)),
                    ),
                  ?below,
                ],
              ),
            ),
            if (trailing != null || trailingText != null) const SizedBox(width: 12),
            ?trailing,
            if (trailingText != null)
              Text(
                trailingText!,
                style: TextStyle(
                  fontSize: 14,
                  color: trailingAccent ? c.accent : c.mute,
                  fontWeight: trailingAccent ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            if (menu)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text('···', style: TextStyle(fontSize: 14, color: c.mute)),
              ),
          ],
        ),
      ),
    );
  }
}

/// A column of [ListRow]s with a hairline above the first one.
class Hairlines extends StatelessWidget {
  const Hairlines({super.key, required this.children, this.top = 0});
  final List<Widget> children;
  final double top;

  @override
  Widget build(BuildContext context) => Container(
    margin: EdgeInsets.only(top: top),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.c.line)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );
}

/// Plain-text tabs (`.seg`): the active one is underlined in the accent colour.
class Seg<T> extends StatelessWidget {
  const Seg({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
    required this.label,
    this.fontSize = 13,
    this.gap = 16,
    this.spread = false,
  });

  final List<T> values;
  final T? selected;
  final ValueChanged<T> onChanged;
  final String Function(T) label;
  final double fontSize;
  final double gap;

  /// Spread the tabs over the full width.
  final bool spread;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final items = [
      for (final v in values)
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(v),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Container(
              padding: const EdgeInsets.only(bottom: 2),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: v == selected ? c.accent : Colors.transparent, width: 1.5)),
              ),
              child: Text(
                label(v),
                style: TextStyle(
                  fontSize: fontSize,
                  color: v == selected ? c.text : c.mute,
                  fontWeight: v == selected ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
    ];
    if (spread) {
      return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: items);
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++) ...[if (i > 0) SizedBox(width: gap), items[i]],
        ],
      ),
    );
  }
}

enum EventKind { done, pending, now, future }

/// Timeline of events with a thin vertical line and dots (`.tl` / `.ev`).
class CalmTimeline extends StatelessWidget {
  const CalmTimeline({super.key, required this.children, this.top = 30});
  final List<Widget> children;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Stack(
      children: [
        Positioned(left: 4, top: 10, bottom: 10, child: Container(width: 1, color: context.c.line)),
        Padding(
          padding: const EdgeInsets.only(left: 22),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ],
    ),
  );
}

class TimelineEvent extends StatelessWidget {
  const TimelineEvent({
    super.key,
    required this.kind,
    required this.time,
    required this.title,
    this.trailing,
    this.trailingWidget,
    this.trailingLink = false,
    this.timeColor,
    this.onTap,
    this.onLongPress,
    this.child,
  });

  final EventKind kind;
  final String time;
  final String title;
  final String? trailing;
  final Widget? trailingWidget;

  /// Shows the trailing text as an accent link ("Review", "Start →").
  final bool trailingLink;
  final Color? timeColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Extra content below the title (e.g. the steppers of the current set).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (fill, border, opacity) = switch (kind) {
      EventKind.done => (c.accent, c.accent, 1.0),
      EventKind.pending => (c.warn, c.warn, 1.0),
      EventKind.now => (c.bg, c.accent, 1.0),
      EventKind.future => (c.bg, c.mute, 0.5),
    };
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -22,
            top: 14,
            child: Opacity(
              opacity: opacity,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: Border.all(color: border, width: 1.5),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 9, bottom: 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(time, style: AppText.caption(c).copyWith(color: timeColor)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(fontSize: 15, color: kind == EventKind.future ? c.mute : c.text),
                      ),
                    ),
                    ?trailingWidget,
                    if (trailing != null)
                      Text(
                        trailing!,
                        style: trailingLink
                            ? TextStyle(fontSize: 14, color: c.accent, fontWeight: FontWeight.w500)
                            : TextStyle(fontSize: 14, color: c.mute),
                      ),
                  ],
                ),
                ?child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
