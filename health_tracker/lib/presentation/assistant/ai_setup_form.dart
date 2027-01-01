import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/theme.dart';
import '../../core/assistant/domain/ai_provider_entity.dart';
import '../../core/assistant/state/assistant_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../common/widgets/widgets.dart';

/// Choose an AI and enter its key (F-AI-02, F-AI-06). Used by the onboarding and by Me → AI assistant.
/// The surrounding screen has the button and calls `aiSetupProvider.connect()`.
class AiSetupForm extends ConsumerStatefulWidget {
  const AiSetupForm({super.key, this.offerNone = false, this.choose = true});

  /// Shows "No AI" as the first choice.
  final bool offerNone;

  /// False when the provider is already decided.
  final bool choose;

  @override
  ConsumerState<AiSetupForm> createState() => _AiSetupFormState();
}

class _AiSetupFormState extends ConsumerState<AiSetupForm> {
  late final TextEditingController _key;
  late final TextEditingController _url;

  @override
  void initState() {
    super.initState();
    final s = ref.read(aiSetupProvider);
    _key = TextEditingController(text: s.apiKey);
    _url = TextEditingController(text: s.serverUrl);
  }

  @override
  void dispose() {
    _key.dispose();
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = ref.watch(aiSetupProvider);
    final n = ref.read(aiSetupProvider.notifier);
    final p = s.provider;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.choose)
          RadioList<AiProvider?>(
            values: [if (widget.offerNone) null, ...AiProvider.values],
            selected: p,
            label: (v) => v?.label ?? l10n.noAi,
            hint: (v) => switch (v) {
              null => l10n.noAiHint,
              AiProvider.ollama => l10n.ollamaHint,
              _ => l10n.ownKeyHint,
            },
            onChanged: (v) {
              if (s.busy || v == p) return;
              _key.clear();
              _url.clear();
              n.select(v);
            },
          ),
        if (p != null) ...[
          const SizedBox(height: 14),
          if (p.hasServerUrl)
            FieldInput(label: l10n.serverAddress, controller: _url, hint: l10n.serverAddressHint, onChanged: n.setUrl),
          FieldInput(
            label: p.needsKey ? l10n.providerApiKey(p.label) : l10n.apiKeyOllama,
            controller: _key,
            secret: true,
            onChanged: n.setKey,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextLink(
                l10n.createKey,
                size: 13,
                onTap: () => launchUrl(Uri.parse(p.keyUrl), mode: LaunchMode.externalApplication),
              ),
            ),
          ),
          if (s.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(ExceptionMapper.message(s.error!), style: AppText.small(c).copyWith(color: c.warn)),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(p.needsKey ? l10n.aiCostNote(p.label) : l10n.aiServerNote, style: AppText.tiny(c)),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l10n.dictationNote, style: AppText.tiny(c)),
          ),
        ],
      ],
    );
  }
}
