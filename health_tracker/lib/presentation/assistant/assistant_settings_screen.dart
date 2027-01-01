import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../core/assistant/domain/ai_provider_entity.dart';
import '../../core/assistant/domain/assistant_config_entity.dart';
import '../../core/assistant/domain/data_access_policy_entity.dart';
import '../../core/assistant/state/assistant_provider.dart';
import '../../core/assistant/state/data_access_provider.dart';
import '../../core/training_check/data/training_check_repo_impl.dart';
import '../../core/training_check/domain/training_check_entity.dart';
import '../../core/training_check/state/training_check_provider.dart';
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
        title: l10n.providerModel(p.label),
        values: [if (!models.contains(current)) current, ...models],
        label: (m) => m,
        subtitle: (m) => m == p.defaultModel ? l10n.recommended : null,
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
      top: TopRow(left: BackLink(l10n.navMe)),
      children: [
        ScreenTitle(l10n.aiAssistant),
        SubText(l10n.aiSettingsSub),
        const SizedBox(height: 18),
        RadioList<AiProvider?>(
          values: const [null, ...AiProvider.values],
          selected: p,
          label: (v) => v?.label ?? l10n.off,
          hint: (v) => v == null ? null : cfg.models[v] ?? l10n.notSetUp,
          onChanged: (v) => _select(v, cfg),
        ),
        if (p != null) ...[
          SectionLabel(p.label),
          Hairlines(
            top: 6,
            children: [
              ListRow(
                title: l10n.model,
                subtitle: cfg.model,
                trailingText: _loadingModels ? '…' : l10n.change,
                trailingAccent: !_loadingModels,
                onTap: _loadingModels ? null : () => _pickModel(p, cfg.model!),
              ),
              ListRow(
                title: p.hasServerUrl ? l10n.serverAndKey : l10n.apiKey,
                subtitle: p.hasServerUrl ? cfg.ollamaUrl : l10n.savedOnPhone,
                trailingText: l10n.change,
                trailingAccent: true,
                onTap: () => Routes.push<bool>(context, AiSetupScreen(provider: p)),
              ),
              ListRow(
                title: l10n.removeThing(p.label),
                subtitle: p.hasServerUrl ? l10n.forgetsServer : l10n.deletesKey,
                onDelete: () async {
                  if (await confirmDelete(
                    context,
                    p.label,
                    title: l10n.removeQuestion(p.label),
                    message: l10n.keyDeleted,
                    verb: l10n.remove,
                  )) {
                    await ref.read(forgetProviderProvider)(p);
                  }
                },
              ),
            ],
          ),
        ],
        SectionLabel(l10n.whatAiReads),
        for (final cat in DataCategory.values)
          SwitchRow(title: cat.title, value: policy.allows(cat), onChanged: (_) => access.toggle(cat)),
        SwitchRow(
          title: l10n.allowProposals,
          subtitle: l10n.allowProposalsSub,
          value: policy.proposalsEnabled,
          onChanged: access.setProposals,
        ),
        if (p != null && policy.allowsTrainingCheck)
          SwitchRow(
            title: l10n.autoCheckTraining,
            subtitle: l10n.autoCheckTrainingSub(TrainingCheck.interval.inDays),
            value: ref.watch(trainingCheckProvider).value?.auto ?? false,
            onChanged: (v) => ref.read(trainingCheckRepoProvider).setAuto(v),
          ),
        Hairlines(
          top: 26,
          children: [
            ListRow(
              title: l10n.aiActivity,
              subtitle: l10n.activityLogSub,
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
