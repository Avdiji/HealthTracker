import 'package:flutter/material.dart';

import '../../../config/theme.dart';
import '../../../l10n/l10n.dart';
import '../../../utils/extensions/date_ext.dart';

/// Swipe left / right to move through days, weeks or months. Stops at the present.
class PeriodSwipe extends StatelessWidget {
  const PeriodSwipe({super.key, required this.atPresent, required this.onShift, required this.child});
  final bool atPresent;

  /// Called with -1 (back) or 1 (forward).
  final ValueChanged<int> onShift;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onHorizontalDragEnd: (d) {
      final v = d.primaryVelocity ?? 0;
      if (v > 300) onShift(-1);
      if (v < -300 && !atPresent) onShift(1);
    },
    child: child,
  );
}

/// Date in the top row of a tab: tap for the calendar, "· now" or a long press for today.
class PeriodLabel extends StatelessWidget {
  const PeriodLabel(this.text, {super.key, required this.date, required this.atPresent, required this.onChanged});
  final String text;
  final DateTime date;
  final bool atPresent;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        final today = Days.today;
        final d = await showDatePicker(
          context: context,
          // Moving by weeks can leave the date later in the current week.
          initialDate: date.isAfter(today) ? today : date,
          firstDate: DateTime(2020),
          lastDate: today,
        );
        if (d != null && context.mounted) onChanged(d);
      },
      onLongPress: () => onChanged(Days.today),
      child: Row(
        children: [
          // Shortened before "· now" gets pushed out.
          Flexible(
            child: Text(text, style: AppText.small(c), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          if (!atPresent)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(Days.today),
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text('· ${l10n.now}', style: AppText.small(c).copyWith(color: c.accent)),
              ),
            ),
        ],
      ),
    );
  }
}
