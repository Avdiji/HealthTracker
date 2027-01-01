import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/approvals/state/pending_proposals_provider.dart';
import '../../core/sessions/state/active_session_provider.dart';
import '../common/widgets/widgets.dart';
import '../dashboard/dashboard_screen.dart';
import '../nutrition/food_stats_screen.dart';
import '../session/active_session_screen.dart';
import '../settings/me_screen.dart';
import '../train/train_screen.dart';

/// Index of the current tab; other screens can switch tabs (e.g. "Start →" in the overview).
final class HomeTabNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void go(int i) => state = i;
}

final homeTabProvider = NotifierProvider<HomeTabNotifier, int>(HomeTabNotifier.new);

/// Four text tabs: Overview, Train, Food, Me. A warn dot on Overview when proposals wait (F-AP-04).
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static List<String> get _tabs => [l10n.navOverview, l10n.navTrain, l10n.navFood, l10n.navMe];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final tab = ref.watch(homeTabProvider);
    final pending = ref.watch(pendingCountProvider);
    final running = ref.watch(runningSessionProvider).value;
    return PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(homeTabProvider.notifier).go(0);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: tab,
            children: const [DashboardScreen(), TrainScreen(), FoodStatsScreen(), MeScreen()],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (running != null)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Routes.push(context, const ActiveSessionScreen()),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: c.line)),
                    ),
                    child: Row(
                      children: [
                        StatusDot(c.accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.runningNamed(running.displayName),
                            style: TextStyle(fontSize: 13, color: c.text),
                          ),
                        ),
                        Text(l10n.resumeArrow, style: AppText.link(c).copyWith(fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              SizedBox(
                height: 66,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (var i = 0; i < _tabs.length; i++)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => ref.read(homeTabProvider.notifier).go(i),
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _tabs[i],
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: i == tab ? c.text : c.mute,
                                    fontWeight: i == tab ? FontWeight.w500 : FontWeight.w400,
                                  ),
                                ),
                                if (i == 0 && pending > 0)
                                  Padding(padding: const EdgeInsets.only(left: 4), child: StatusDot(c.warn, size: 6)),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
