import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../core/plans/state/plan_provider.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/widgets.dart';
import 'plan_editor_screen.dart';

/// All plans; one can be active (F-WO-03).
class PlanListScreen extends ConsumerWidget {
  const PlanListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CalmScaffold(
      scroll: true,
      top: TopRow(
        left: const BackLink('Train'),
        right: TextLink('＋ Plan', size: 13, onTap: () => Routes.push(context, const PlanEditorScreen())),
      ),
      children: [
        const ScreenTitle('Plans'),
        AsyncView(
          ref.watch(plansProvider),
          builder: (plans) => Hairlines(
            top: 18,
            children: [
              for (final p in plans)
                ListRow(
                  title: p.name,
                  subtitle: '${DateFmt.dayMonth(p.startDate)} · ${p.weeks} weeks · ${p.weekdaysLabel}',
                  trailing: p.isActive
                      ? const Tag('active')
                      : TextLink('Activate', size: 13, onTap: () => ref.read(setActivePlanProvider)(p.id)),
                  onTap: () => Routes.push(context, PlanEditorScreen(plan: p)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
