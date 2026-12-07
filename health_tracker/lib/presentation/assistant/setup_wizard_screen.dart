import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../core/assistant/domain/assistant_connection_entity.dart';
import '../../core/assistant/state/assistant_connection_provider.dart';
import '../../core/assistant/state/setup_wizard_provider.dart';
import '../common/widgets/widgets.dart';
import '../onboarding/profile_fields.dart';

/// Guided Claude setup: relay → pairing → custom connector → test (F-AI-07).
class SetupWizardScreen extends ConsumerStatefulWidget {
  const SetupWizardScreen({super.key});

  @override
  ConsumerState<SetupWizardScreen> createState() => _SetupWizardScreenState();
}

class _SetupWizardScreenState extends ConsumerState<SetupWizardScreen> {
  WizardStep _step = WizardStep.need;
  final _url = TextEditingController();
  final _pairKey = TextEditingController();
  bool _privacy = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final s = ref.read(setupWizardProvider);
      if (s.relayUrl.isNotEmpty) _url.text = s.relayUrl;
      final cfg = ref.read(assistantConfigProvider).value;
      if (cfg?.privacyAccepted ?? false) setState(() => _privacy = true);
    });
  }

  @override
  void dispose() {
    _url.dispose();
    _pairKey.dispose();
    super.dispose();
  }

  void _go(WizardStep s) => setState(() => _step = s);

  Future<void> _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final w = ref.watch(setupWizardProvider);
    final i = _step.index;
    return PopScope(
      canPop: i == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(WizardStep.values[i - 1]);
      },
      child: CalmScaffold(
        scroll: true,
        top: Column(
          children: [
            TopRow(
              left: i == 0 ? const CloseLink() : BackLink('Back', onTap: () => _go(WizardStep.values[i - 1])),
              right: Text('${i + 1} / ${WizardStep.values.length}', style: AppText.small(context.c)),
            ),
            StepBars(count: WizardStep.values.length, done: i + 1, top: 8),
          ],
        ),
        bottom: _bottom(w),
        children: [
          ScreenTitle(_step.title, top: 34),
          ...switch (_step) {
            WizardStep.need => _need(),
            WizardStep.deploy => _deploy(w),
            WizardStep.pair => _pair(w),
            WizardStep.connector => _connector(w),
            WizardStep.test => _test(),
          },
          if (w.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(w.error!, style: AppText.small(context.c).copyWith(color: context.c.warn)),
            ),
        ],
      ),
    );
  }

  Widget _bottom(WizardState w) {
    final n = ref.read(setupWizardProvider.notifier);
    return switch (_step) {
      WizardStep.need => PillButton(
        'Continue',
        onPressed: _privacy
            ? () async {
                await ref.read(updateAssistantConfigProvider)((c) => c.copyWith(privacyAccepted: true));
                _go(WizardStep.deploy);
              }
            : null,
      ),
      WizardStep.deploy => PillButton(
        w.pingMs == null ? 'Check relay' : 'Continue',
        busy: w.busy,
        onPressed: () async {
          if (w.pingMs != null) return _go(WizardStep.pair);
          n.setRelayUrl(_url.text);
          await n.check();
        },
      ),
      WizardStep.pair => PillButton(
        w.connectorUrl == null || w.pairedAt == null ? 'Pair this phone' : 'Continue',
        busy: w.busy,
        onPressed: () async {
          if (w.connectorUrl != null && w.pairedAt != null) return _go(WizardStep.connector);
          final ok = await n.pair(pairKey: _pairKey.text.trim().isEmpty ? null : _pairKey.text.trim());
          if (ok) _go(WizardStep.connector);
        },
      ),
      WizardStep.connector => PillButton('I added it', onPressed: () => _go(WizardStep.test)),
      WizardStep.test => PillButton(
        'Done',
        onPressed: () async {
          await ref.read(updateAssistantConfigProvider)((c) => c.copyWith(setupDone: true, enabled: true));
          if (mounted) Navigator.pop(context);
        },
      ),
    };
  }

  List<Widget> _need() {
    final c = context.c;
    return [
      const SubText(
        'Claude can read your data and propose meals, workouts and plans. Optional – the app works fully without it.',
        top: 8,
      ),
      const Hairlines(
        top: 22,
        children: [
          ListRow(
            title: 'A Claude account',
            subtitle: 'Free works with one custom connector; Pro or Max have more room.',
          ),
          ListRow(title: 'A free Cloudflare account', subtitle: 'Hosts your own small relay. It stores nothing.'),
          ListRow(title: 'About 10 minutes', subtitle: 'Once. Afterwards it just works.'),
        ],
      ),
      const SectionLabel('Privacy'),
      const SubText(
        'When Claude uses the connector, the data it asks for is sent to Anthropic and handled under your Claude account terms. '
        'You choose what is shared in Me → Claude, every request is logged on this phone, and nothing Claude suggests is saved '
        'until you approve it.',
        top: 8,
      ),
      ListRow(
        leading: CheckDot(on: _privacy, onTap: () => setState(() => _privacy = !_privacy)),
        title: 'I understand',
        onTap: () => setState(() => _privacy = !_privacy),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text('You can switch it off any time.', style: AppText.tiny(c)),
      ),
    ];
  }

  List<Widget> _deploy(WizardState w) {
    final n = ref.read(setupWizardProvider.notifier);
    return [
      const SubText(
        'The relay gives Claude an HTTPS address that reaches this phone. It runs in your own Cloudflare account.',
        top: 8,
      ),
      Hairlines(
        top: 22,
        children: [
          ListRow(
            title: '1 · Open the deploy page',
            subtitle: 'tools/mcp_relay in the HealthTracker repository',
            trailingText: '↗',
            trailingAccent: true,
            onTap: () => _open('${AppConstants.relayRepoUrl}/tree/main/tools/mcp_relay'),
          ),
          const ListRow(
            title: '2 · Deploy to Cloudflare',
            subtitle: 'Sign in, keep the defaults, press Deploy. Set RELAY_SECRET to any long random text.',
          ),
          const ListRow(
            title: '3 · Copy the worker URL',
            subtitle: 'Looks like https://health-relay.<you>.workers.dev',
          ),
        ],
      ),
      FieldInput(
        label: 'Relay URL',
        controller: _url,
        hint: 'health-relay.you.workers.dev',
        onChanged: (v) => n.setRelayUrl(v),
      ),
      if (w.pingMs != null) SubText('✓ Relay answers · ${w.pingMs} ms', top: 12),
    ];
  }

  List<Widget> _pair(WizardState w) => [
    const SubText(
      'This phone gets its own id and secret from the relay. The secret stays in the phone\'s secure storage and is never exported.',
      top: 8,
    ),
    FieldInput(label: 'Pair key · only if you set PAIR_KEY', controller: _pairKey),
    if (w.pairedAt != null) const SubText('✓ Paired', top: 12),
  ];

  List<Widget> _connector(WizardState w) {
    return [
      const SubText(
        'Add your private connector URL in Claude. Treat it like a password: anyone with it can ask this phone.',
        top: 8,
      ),
      if (w.connectorUrl != null) CodeBlock(w.connectorUrl!, wrap: true, copyHint: 'Copy URL'),
      Hairlines(
        top: 18,
        children: [
          ListRow(
            title: '1 · Copy the URL',
            trailingText: 'Copy',
            trailingAccent: true,
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: w.connectorUrl ?? ''));
              if (mounted) context.toast('Copied');
            },
          ),
          ListRow(
            title: '2 · Open Claude → Settings → Connectors',
            subtitle: 'In a browser: Add custom connector',
            trailingText: '↗',
            trailingAccent: true,
            onTap: () => _open(AppConstants.claudeConnectorSettingsUrl),
          ),
          const ListRow(
            title: '3 · Name it “HealthTracker”, paste the URL, add',
            subtitle: 'No OAuth settings needed.',
          ),
          const ListRow(title: '4 · In a chat, turn the connector on', subtitle: 'Tools menu → HealthTracker'),
        ],
      ),
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: TextLink(
          'Help: custom connectors ↗',
          size: 13,
          onTap: () => _open(AppConstants.claudeHelpCustomConnectorsUrl),
        ),
      ),
    ];
  }

  List<Widget> _test() {
    final c = context.c;
    final status = ref.watch(assistantConnectionProvider);
    final cfg = ref.watch(assistantConfigProvider).value;
    final called = cfg?.lastCallAt != null;
    return [
      const SubText('Ask Claude something like:', top: 8),
      const CodeBlock('Use HealthTracker and ping my phone.', copyHint: 'Copy'),
      Hairlines(
        top: 22,
        children: [
          ListRow(
            title: 'Phone ↔ relay',
            subtitle: switch (status) {
              ConnectionStatus.connected => 'connected',
              ConnectionStatus.connecting => 'connecting …',
              ConnectionStatus.error => 'can\'t connect · check the URL',
              _ => status.name,
            },
            trailing: _dot(c, status == ConnectionStatus.connected),
          ),
          ListRow(
            title: 'Claude → phone',
            subtitle: called ? 'last call ${cfg!.lastTool ?? ''}' : 'waiting for the first call',
            trailing: _dot(c, called),
          ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: TextLink('Reconnect', size: 13, onTap: () => ref.read(assistantConnectionProvider.notifier).reconnect()),
      ),
    ];
  }

  Widget _dot(AppColors c, bool on) => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: on ? c.accent : Colors.transparent,
      border: Border.all(color: on ? c.accent : c.mute),
    ),
  );
}
