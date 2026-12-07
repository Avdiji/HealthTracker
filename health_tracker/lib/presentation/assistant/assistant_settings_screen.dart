import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/assistant/data/assistant_repo_impl.dart';
import '../../core/assistant/domain/assistant_connection_entity.dart';
import '../../core/assistant/domain/assistant_usecases.dart';
import '../../core/assistant/domain/data_access_policy_entity.dart';
import '../../core/assistant/state/assistant_connection_provider.dart';
import '../../core/assistant/state/data_access_provider.dart';
import '../../core/assistant/state/setup_wizard_provider.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/widgets.dart';
import 'activity_log_screen.dart';
import 'setup_wizard_screen.dart';

/// Claude settings: on/off, connection mode, data access, connector URL, activity (F-AI-05 / 09 / 10).
class AssistantSettingsScreen extends ConsumerWidget {
  const AssistantSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final cfg = ref.watch(assistantConfigProvider).value ?? const AssistantConfig();
    final status = ref.watch(assistantConnectionProvider);
    final policy = ref.watch(dataAccessPolicyProvider).value ?? const DataAccessPolicy();
    final upd = ref.read(updateAssistantConfigProvider);
    final access = ref.read(dataAccessActionsProvider);
    return CalmScaffold(
      scroll: true,
      top: const TopRow(left: BackLink('Me')),
      children: [
        const ScreenTitle('Claude'),
        SubText(
          !cfg.enabled
              ? 'Off'
              : switch (status) {
                  ConnectionStatus.connected =>
                    'Connected${cfg.lastCallAt == null ? '' : ' · last call ${DateFmt.relativeDays(cfg.lastCallAt!)} ${DateFmt.time(cfg.lastCallAt!)}'}',
                  ConnectionStatus.connecting => 'Connecting …',
                  ConnectionStatus.error => 'Can\'t reach the relay – retrying',
                  ConnectionStatus.offline => 'No internet',
                  _ => 'Not connected',
                },
        ),
        ListRow(
          title: 'Connect to Claude',
          subtitle: 'Off = Claude can\'t reach this phone',
          trailing: CalmSwitch(
            value: cfg.enabled,
            onChanged: (v) => upd((x) => x.copyWith(enabled: v)),
          ),
        ),
        const SectionLabel('Keep the connection'),
        RadioList<ConnectionMode>(
          values: ConnectionMode.values,
          selected: cfg.mode,
          label: (m) => m.label,
          hint: (m) => m == ConnectionMode.appOpen
              ? 'Stays up 10 min after you leave, so hand-offs to the Claude app work'
              : 'A small notification keeps it running; uses a bit more battery',
          onChanged: (m) => upd((x) => x.copyWith(mode: m)),
        ),
        const SectionLabel('What Claude may read'),
        for (final cat in DataCategory.values)
          ListRow(
            title: cat.label,
            trailing: CalmSwitch(value: policy.allows(cat), onChanged: (_) => access.toggle(cat)),
          ),
        ListRow(
          title: 'Allow proposals',
          subtitle: 'Claude can suggest changes. You approve each one.',
          trailing: CalmSwitch(value: policy.proposalsEnabled, onChanged: access.setProposals),
        ),
        const SectionLabel('Connector'),
        Hairlines(
          top: 6,
          children: [
            ListRow(
              title: 'Activity',
              subtitle: 'Every request Claude made',
              trailingText: '›',
              onTap: () => Routes.push(context, const ActivityLogScreen()),
            ),
            ListRow(
              title: 'Copy connector URL',
              trailingText: 'Copy',
              trailingAccent: true,
              onTap: () async {
                final url = await GetConnectorUrlUseCase(ref.read(assistantRepoProvider))();
                await Clipboard.setData(ClipboardData(text: url ?? ''));
                if (context.mounted) context.toast('Copied');
              },
            ),
            ListRow(
              title: 'New connector URL',
              subtitle: 'The old URL stops working. Update it in Claude.',
              onTap: () async {
                if (!await confirm(
                  context,
                  title: 'Create a new connector URL?',
                  message: 'The current one stops working right away.',
                  confirmLabel: 'Create',
                )) {
                  return;
                }
                await ref.read(setupWizardProvider.notifier).rotate();
                final url = ref.read(setupWizardProvider).connectorUrl;
                await Clipboard.setData(ClipboardData(text: url ?? ''));
                if (context.mounted) context.toast('New URL copied');
              },
            ),
            ListRow(
              title: 'Setup guide',
              trailingText: '›',
              onTap: () => Routes.push(context, const SetupWizardScreen()),
            ),
            ListRow(
              titleWidget: Text('Disconnect and forget', style: TextStyle(color: c.warn, fontSize: 15)),
              title: '',
              onTap: () async {
                if (!await confirm(
                  context,
                  title: 'Forget this pairing?',
                  message: 'Claude loses access at once. You can pair again later.',
                  confirmLabel: 'Forget',
                  destructive: true,
                )) {
                  return;
                }
                await ForgetPairingUseCase(ref.read(assistantRepoProvider))();
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
