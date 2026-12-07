import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/approvals/state/pending_proposals_provider.dart';
import '../../core/assistant/domain/assistant_connection_entity.dart';
import '../../core/assistant/state/assistant_connection_provider.dart';
import '../../core/body/state/body_provider.dart';
import '../../core/nutrition/state/nutrition_goal_provider.dart';
import '../../core/settings/state/profile_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../approvals/approvals_inbox_screen.dart';
import '../assistant/assistant_settings_screen.dart';
import '../assistant/setup_wizard_screen.dart';
import '../common/widgets/widgets.dart';
import '../imports/backup_screen.dart';
import '../progress/body_screen.dart';
import '../progress/progress_screen.dart';
import 'app_settings_screen.dart';
import 'profile_screen.dart';
import 'targets_screen.dart';

/// Me tab: profile, progress, body, targets, Claude, backup, settings.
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
    final status = ref.watch(assistantConnectionProvider);
    final pending = ref.watch(pendingCountProvider);
    final paired = cfg?.isPaired ?? false;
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
            '${profile.age} y · ${u.fmtLength(profile.heightCm)} ${u.l} · ${profile.goal.label.toLowerCase()}',
        ]),
        Hairlines(
          top: 30,
          children: [
            ListRow(
              title: 'Progress',
              subtitle: 'Exercises, records, energy',
              trailingText: '›',
              onTap: () => Routes.push(context, const ProgressScreen()),
            ),
            ListRow(
              title: 'Body',
              subtitle: 'Weight and measurements',
              trailingText: '›',
              onTap: () => Routes.push(context, const BodyScreen()),
            ),
            ListRow(
              title: 'Daily targets',
              subtitle: goal == null ? 'not set' : '${u.energyWithUnit(goal.kcal)} · ${goal.protein.round()} g protein',
              trailingText: '›',
              onTap: () => Routes.push(context, const TargetsScreen()),
            ),
            ListRow(
              title: 'Profile',
              subtitle: 'Used to estimate burned energy',
              trailingText: '›',
              onTap: () => Routes.push(context, const ProfileScreen()),
            ),
          ],
        ),
        Hairlines(
          top: 26,
          children: [
            ListRow(
              title: 'Claude',
              subtitle: !paired
                  ? 'Optional · off'
                  : !(cfg?.enabled ?? false)
                  ? 'Paused'
                  : switch (status) {
                      ConnectionStatus.connected => 'Connected',
                      ConnectionStatus.connecting => 'Connecting …',
                      ConnectionStatus.error => 'Can\'t reach the relay',
                      _ => 'Off while the app is closed',
                    },
              trailing: paired && (cfg?.enabled ?? false)
                  ? Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: status == ConnectionStatus.connected ? c.accent : c.mute,
                      ),
                    )
                  : Text('Set up', style: AppText.link(c).copyWith(fontSize: 13)),
              onTap: () => Routes.push(context, paired ? const AssistantSettingsScreen() : const SetupWizardScreen()),
            ),
            if (paired || pending > 0)
              ListRow(
                title: 'From Claude',
                subtitle: pending == 0 ? 'Nothing waiting' : '$pending waiting for review',
                trailing: pending > 0 ? Tag('$pending', tone: TagTone.warn) : null,
                trailingText: pending > 0 ? null : '›',
                onTap: () => Routes.push(context, const ApprovalsInboxScreen()),
              ),
          ],
        ),
        Hairlines(
          top: 26,
          children: [
            ListRow(
              title: 'Backup & import',
              subtitle: 'JSON export, CSV and file import',
              trailingText: '›',
              onTap: () => Routes.push(context, const BackupScreen()),
            ),
            ListRow(
              title: 'Settings',
              subtitle: 'Units, theme, rest timer',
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
