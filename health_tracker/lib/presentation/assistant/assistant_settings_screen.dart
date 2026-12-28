import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../core/assistant/domain/ai_provider_entity.dart';
import '../../core/assistant/domain/assistant_config_entity.dart';
import '../../core/assistant/domain/data_access_policy_entity.dart';
import '../../core/assistant/state/assistant_provider.dart';
import '../../core/assistant/state/data_access_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../common/widgets/widgets.dart';
import 'activity_log_screen.dart';
import 'ai_setup_screen.dart';

/// AI settings: provider, model, key, data access, activity (F-AI-02 / 06 / 09 / 10).
class AssistantSettingsScreen extends ConsumerStatefulWidget {
  const AssistantSettingsScreen({super.key});

  @override
  ConsumerState<AssistantSettingsScreen> createState() => _AssistantSettingsScreenState();
}

class _AssistantSettingsScreenState extends ConsumerState<AssistantSettingsScreen> {
  bool _loadingModels = false;

  /// Switches at once when the provider is set up, else asks for its key.
  Future<void> _select(AiProvider? p, AssistantConfig cfg) async {
    if (p == null || cfg.isSetUp(p)) {
      await ref.read(activateProviderProvider)(p);
    } else {
      await Routes.push<bool>(context, AiSetupScreen(provider: p));
    }
  }

  Future<void> _pickModel(AiProvider p, String current) async {
    setState(() => _loadingModels = true);
    try {
      final (client, _) = await ref.read(getActiveClientProvider)();
      final models = await client.listModels();
      if (!mounted) return;
      final m = await pickOne<String>(
        context,
        title: '${p.label} model',
        values: [if (!models.contains(current)) current, ...models],
        label: (m) => m,
        subtitle: (m) => m == p.defaultModel ? 'Recommended' : null,
        selected: current,
      );
      if (m != null) await ref.read(setModelProvider)(p, m);
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
    } finally {
      if (mounted) setState(() => _loadingModels = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = ref.watch(assistantConfigProvider).value ?? const AssistantConfig();
    final policy = ref.watch(dataAccessPolicyProvider).value ?? const DataAccessPolicy();
    final access = ref.read(dataAccessActionsProvider);
    final p = cfg.provider;
    return CalmScaffold(
      top: const TopRow(left: BackLink('Me')),
      children: [
        const ScreenTitle('AI assistant'),
        const SubText('Optional. Switch whenever you like; every key is kept until you remove it.'),
        const SizedBox(height: 18),
        RadioList<AiProvider?>(
          values: const [null, ...AiProvider.values],
          selected: p,
          label: (v) => v?.label ?? 'Off',
          hint: (v) => v == null ? null : cfg.models[v] ?? 'Not set up',
          onChanged: (v) => _select(v, cfg),
        ),
        if (p != null) ...[
          SectionLabel(p.label),
          Hairlines(
            top: 6,
            children: [
              ListRow(
                title: 'Model',
                subtitle: cfg.model,
                trailingText: _loadingModels ? '…' : 'Change',
                trailingAccent: !_loadingModels,
                onTap: _loadingModels ? null : () => _pickModel(p, cfg.model!),
              ),
              ListRow(
                title: p.hasServerUrl ? 'Server & API key' : 'API key',
                subtitle: p.hasServerUrl ? cfg.ollamaUrl : 'Saved on this phone',
                trailingText: 'Change',
                trailingAccent: true,
                onTap: () => Routes.push<bool>(context, AiSetupScreen(provider: p)),
              ),
              ListRow(
                title: 'Remove ${p.label}',
                subtitle: p.hasServerUrl ? 'Forgets the server and key' : 'Deletes the key from this phone',
                onDelete: () async {
                  if (await confirmDelete(
                    context,
                    p.label,
                    message: 'The key is deleted from this phone. Your data stays.',
                    verb: 'Remove',
                  )) {
                    await ref.read(forgetProviderProvider)(p);
                  }
                },
              ),
            ],
          ),
        ],
        const SectionLabel('What the AI may read'),
        for (final cat in DataCategory.values)
          SwitchRow(title: cat.label, value: policy.allows(cat), onChanged: (_) => access.toggle(cat)),
        SwitchRow(
          title: 'Allow proposals',
          subtitle: 'New entries, changes and deletions. You approve each one.',
          value: policy.proposalsEnabled,
          onChanged: access.setProposals,
        ),
        Hairlines(
          top: 26,
          children: [
            ListRow(
              title: 'Activity',
              subtitle: 'Every request and what the AI read',
              trailingText: '›',
              onTap: () => Routes.push(context, const ActivityLogScreen()),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
