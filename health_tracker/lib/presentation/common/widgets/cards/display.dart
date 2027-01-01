import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../config/theme.dart';
import '../../../../l10n/l10n.dart';
import '../layout.dart';

/// The one large, light number of a screen (Inter 300).
class HeroNumber extends StatelessWidget {
  const HeroNumber(this.value, {super.key, this.unit, this.size = 64, this.top = 34, this.cursor = false, this.color});
  final String value;
  final String? unit;
  final double size;
  final double top;
  final bool cursor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: AppText.hero(c).copyWith(fontSize: size, letterSpacing: size >= 60 ? -2.5 : -1.5, color: color),
            ),
          ),
          if (cursor) Container(width: 2, height: size * 0.8, color: c.accent, margin: const EdgeInsets.only(left: 4)),
          if (unit != null)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(unit!, style: TextStyle(fontSize: 20, color: c.mute)),
            ),
        ],
      ),
    );
  }
}

/// Line under the hero number: muted text left and right; [Bold] parts are rendered in the text colour.
class HeroLabel extends StatelessWidget {
  const HeroLabel(this.left, {super.key, this.right, this.top = 8, this.rightColor});
  final List<Object> left;
  final List<Object>? right;
  final double top;
  final Color? rightColor;

  static List<InlineSpan> spans(BuildContext context, List<Object> parts) => [
    for (final p in parts)
      if (p is Bold)
        TextSpan(
          text: p.text,
          style: TextStyle(color: context.c.text, fontWeight: FontWeight.w500),
        )
      else if (p is InlineSpan)
        p
      else
        TextSpan(text: '$p'),
  ];

  @override
  Widget build(BuildContext context) {
    final style = AppText.label(context.c);
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text.rich(TextSpan(style: style, children: spans(context, left))),
          ),
          if (right != null)
            Text.rich(
              TextSpan(
                style: style.copyWith(color: rightColor),
                children: spans(context, right!),
              ),
              textAlign: TextAlign.right,
            ),
        ],
      ),
    );
  }
}

/// Marks a part of a [HeroLabel] as emphasised.
final class Bold {
  const Bold(this.text);
  final String text;
}

/// 2 px progress line.
class HairlineProgress extends StatelessWidget {
  const HairlineProgress(this.fraction, {super.key, this.top = 10, this.color, this.opacity = 1});
  final double fraction;
  final double top;
  final Color? color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(1),
        child: SizedBox(
          height: 2,
          child: Stack(
            children: [
              Container(color: c.line),
              FractionallySizedBox(
                widthFactor: fraction.isNaN ? 0 : fraction.clamp(0, 1),
                child: Container(color: (color ?? c.accent).withValues(alpha: opacity)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Protein ──── 96 / 160 g"
class MacroBar extends StatelessWidget {
  const MacroBar({
    super.key,
    required this.label,
    this.fraction,
    required this.value,
    this.labelWidth = 62,
    this.valueWidth = 74,
  });
  final String label;
  final double? fraction;
  final String value;
  final double labelWidth;
  final double valueWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          SizedBox(
            width: labelWidth,
            child: Text(label, style: TextStyle(fontSize: 13, color: c.mute)),
          ),
          const SizedBox(width: 10),
          Expanded(child: HairlineProgress(fraction ?? 0, top: 0, color: (fraction ?? 0) > 1.1 ? c.amber : null)),
          const SizedBox(width: 10),
          SizedBox(
            width: valueWidth,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 13, color: fraction == null ? c.mute : c.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom statistics: "3/4 workouts · 152 g avg protein · −0.5 kg this week".
class StatsRow extends StatelessWidget {
  const StatsRow(this.stats, {super.key, this.top = 24});
  final List<(String, String)> stats;
  final double top;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Long labels wrap instead of pushing the others out of the screen. The room follows the text: a value is set
          // about twice as large as its label.
          for (final (i, (value, label)) in stats.indexed) ...[
            if (i > 0) const SizedBox(width: 12),
            Flexible(
              flex: math.max(value.length * 2, label.length),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: AppText.stat(c)),
                  const SizedBox(height: 4),
                  Text(label, style: AppText.tiny(c)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Small filled dot: connection status, running workout, waiting proposals.
class StatusDot extends StatelessWidget {
  const StatusDot(this.color, {super.key, this.size = 7});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

enum TagTone { accent, warn, amber }

/// Small pill: "PR", "Review", "new food".
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.tone = TagTone.accent});
  final String text;
  final TagTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fg = switch (tone) {
      TagTone.accent => c.accent,
      TagTone.warn => c.warn,
      TagTone.amber => c.amber,
    };
    final bg = tone == TagTone.accent ? c.soft : fg.withValues(alpha: tone == TagTone.warn ? 0.14 : 0.16);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, color: fg, fontWeight: FontWeight.w500),
      ),
    );
  }
}

/// Monospace block with an optional "Copy" link.
class CodeBlock extends StatelessWidget {
  const CodeBlock(this.text, {super.key, this.copyable = true, this.wrap = false, this.copyHint});
  final String text;
  final bool copyable;
  final bool wrap;
  final String? copyHint;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: c.line.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(10)),
          child: SelectableText(
            text,
            style: TextStyle(fontFamily: 'monospace', fontSize: 11.5, height: 1.7, color: c.text),
            maxLines: wrap ? null : text.split('\n').length,
          ),
        ),
        if (copyable)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                if (copyHint != null) Text(copyHint!, style: AppText.small(c)),
                const Spacer(),
                TextLink(
                  l10n.copy,
                  size: 13,
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: text.replaceAll(RegExp(r'^\$ ', multiLine: true), '')));
                    if (context.mounted) context.toast(l10n.copied);
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Quiet empty state with an optional action.
class EmptyState extends StatelessWidget {
  const EmptyState(this.text, {super.key, this.action, this.onAction, this.top = 30});
  final String text;
  final String? action;
  final VoidCallback? onAction;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top, bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: AppText.small(context.c)),
        if (action != null) TextLink(action!, onTap: onAction, size: 13),
      ],
    ),
  );
}
