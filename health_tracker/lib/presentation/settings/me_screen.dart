import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/approvals/state/pending_proposals_provider.dart';
import '../../core/assistant/state/assistant_provider.dart';
import '../../core/body/state/body_provider.dart';
import '../../core/nutrition/state/nutrition_goal_provider.dart';
import '../../core/settings/state/profile_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../approvals/approvals_inbox_screen.dart';
import '../assistant/ask_ai_screen.dart';
import '../assistant/assistant_settings_screen.dart';
import '../common/widgets/widgets.dart';
import '../imports/backup_screen.dart';
import '../progress/body_screen.dart';
import '../progress/progress_screen.dart';
import 'app_settings_screen.dart';
import 'profile_screen.dart';
import 'targets_screen.dart';
import 'widgets_screen.dart';

/// Me tab: profile, progress, body, targets, AI, backup, settings.
class MeScreen extends ConsumerWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final profile = ref.watch(profileProvider).value;
    final weight = ref.watch(latestWeightProvider);
    final goal = ref.watch(nutritionGoalProvider).value;
    final cfg = ref.watch(assistantConfigProvider).value;
    final pending = ref.watch(pendingCountProvider);
    final ai = ref.watch(assistantAvailableProvider);
    return CalmScaffold(
      embedded: true,
      scroll: true,
      children: [
        GestureDetector(
          onTap: () => Routes.push(context, const BodyScreen()),
          child: HeroNumber(weight == null ? '–' : u.fmtWeight(weight), unit: u.w),
        ),
        HeroLabel([
          if (profile != null)
            '${l10n.ageShort('${profile.age}')} · ${u.fmtLength(profile.heightCm)} ${u.l} · ${l10n.goalInline(profile.goal.name)}',
        ]),
        Hairlines(
          top: 30,
          children: [
            ListRow(
              title: l10n.progress,
              subtitle: l10n.progressSub,
              trailingText: '›',
              onTap: () => Routes.push(context, const ProgressScreen()),
            ),
            ListRow(
              title: l10n.body,
              subtitle: l10n.bodySub,
              trailingText: '›',
              onTap: () => Routes.push(context, const BodyScreen()),
            ),
            ListRow(
              title: l10n.dailyTargets,
              subtitle: goal == null
                  ? l10n.notSet
                  : '${u.energyWithUnit(goal.kcal)} · ${l10n.gramsProtein('${goal.protein.round()}')}',
              trailingText: '›',
              onTap: () => Routes.push(context, const TargetsScreen()),
            ),
            ListRow(
              title: l10n.profile,
              subtitle: l10n.profileSub,
              trailingText: '›',
              onTap: () => Routes.push(context, const ProfileScreen()),
            ),
          ],
        ),
        Hairlines(
          top: 26,
          children: [
            if (ai)
              ListRow(
                title: l10n.askAi,
                subtitle: l10n.askAiSub,
                trailingText: '›',
                onTap: () => Routes.push(context, const AskAiScreen()),
              ),
            if (ai || pending > 0)
              ListRow(
                title: l10n.fromAi,
                subtitle: pending == 0 ? l10n.nothingWaiting : l10n.waitingForReview(pending),
                trailing: pending > 0 ? Tag('$pending', tone: TagTone.warn) : null,
                trailingText: pending > 0 ? null : '›',
                onTap: () => Routes.push(context, const ApprovalsInboxScreen()),
              ),
            ListRow(
              title: l10n.aiAssistant,
              subtitle: ai ? '${cfg!.provider!.label} · ${cfg.model}' : l10n.optionalOff,
              trailing: ai ? null : Text(l10n.setUp, style: AppText.link(c).copyWith(fontSize: 13)),
              trailingText: ai ? '›' : null,
              onTap: () => Routes.push(context, const AssistantSettingsScreen()),
            ),
          ],
        ),
        Hairlines(
          top: 26,
          children: [
            ListRow(
              title: l10n.backupImport,
              subtitle: l10n.backupImportSub,
              trailingText: '›',
              onTap: () => Routes.push(context, const BackupScreen()),
            ),
            ListRow(
              title: l10n.widgets,
              subtitle: l10n.widgetsSub,
              trailingText: '›',
              onTap: () => Routes.push(context, const WidgetsScreen()),
            ),
            ListRow(
              title: l10n.settings,
              subtitle: l10n.settingsSub,
              trailingText: '›',
              onTap: () => Routes.push(context, const AppSettingsScreen()),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
