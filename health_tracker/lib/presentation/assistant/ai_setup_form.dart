import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/theme.dart';
import '../../core/assistant/domain/ai_provider_entity.dart';
import '../../core/assistant/state/assistant_provider.dart';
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
  late final _key = TextEditingController(text: ref.read(aiSetupProvider).apiKey);
  late final _url = TextEditingController(text: ref.read(aiSetupProvider).serverUrl);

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
            label: (v) => v?.label ?? 'No AI',
            hint: (v) => switch (v) {
              null => 'Everything else works without it',
              AiProvider.ollama => 'Your own server at home, or ollama.com',
              _ => 'With your own API key',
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
            FieldInput(label: 'Server address', controller: _url, hint: '192.168.1.20:11434', onChanged: n.setUrl),
          FieldInput(
            label: p.needsKey ? '${p.label} API key' : 'API key · only for ollama.com',
            controller: _key,
            secret: true,
            onChanged: n.setKey,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextLink(
                'Create a key →',
                size: 13,
                onTap: () => launchUrl(Uri.parse(p.keyUrl), mode: LaunchMode.externalApplication),
              ),
            ),
          ),
          if (s.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(s.error!, style: AppText.small(c).copyWith(color: c.warn)),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              '${p.needsKey ? 'You pay ${p.label} for what you use; a ${p.label} subscription does not include API use. ' : 'A plain http address is not encrypted, so only use it in your home network. '}'
              'When you ask something, your question, photos and the data it needs go straight to '
              '${p.needsKey ? p.label : 'this server'}. The key stays on this phone and is never part of a backup.',
              style: AppText.tiny(c),
            ),
          ),
        ],
      ],
    );
  }
}
