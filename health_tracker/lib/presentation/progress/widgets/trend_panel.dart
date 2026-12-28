import 'package:flutter/material.dart';

import '../../../config/theme.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../common/widgets/widgets.dart';

/// One exercise as a plot: name and headline value, a short note, then the curve over time.
class TrendPanel extends StatelessWidget {
  const TrendPanel({
    super.key,
    required this.title,
    required this.value,
    required this.note,
    this.badge,
    this.badgeAccent = false,
    required this.points,
    this.marks = const {},
    this.step = false,
    this.onTap,
  });

  final String title;
  final String value;
  final String note;

  /// Right of the note: "+7.5 kg".
  final String? badge;
  final bool badgeAccent;
  final List<(DateTime, double)> points;

  /// Indices drawn as amber record dots.
  final Set<int> marks;

  /// Stairs instead of a line: a record holds until the next one.
  final bool step;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.line)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: Text(title, style: AppText.body(c))),
                const SizedBox(width: 12),
                Text(value, style: AppText.heading(c)),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Expanded(child: Text(note, style: AppText.tiny(c))),
                if (badge != null)
                  Text(
                    badge!,
                    style: AppText.tiny(c).copyWith(
                      color: badgeAccent ? c.accent : c.mute,
                      fontWeight: badgeAccent ? FontWeight.w500 : null,
                    ),
                  ),
              ],
            ),
            if (points.length > 1) ...[
              const SizedBox(height: 12),
              TrendChart(points, marks: marks, step: step),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(DateFmt.dayMonth(points.first.$1), style: AppText.caption(c)),
                  Text(DateFmt.dayMonth(points.last.$1), style: AppText.caption(c)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
