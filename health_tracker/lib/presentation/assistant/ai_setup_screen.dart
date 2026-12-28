import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/assistant/domain/ai_provider_entity.dart';
import '../../core/assistant/state/assistant_provider.dart';
import '../../services/android/notification_service.dart';
import '../common/widgets/widgets.dart';
import 'ai_setup_form.dart';

/// Sets up one AI provider, or changes its key (F-AI-02). Pops with true when it works.
class AiSetupScreen extends ConsumerStatefulWidget {
  const AiSetupScreen({super.key, this.provider});

  /// Null: the user chooses first.
  final AiProvider? provider;

  @override
  ConsumerState<AiSetupScreen> createState() => _AiSetupScreenState();
}

class _AiSetupScreenState extends ConsumerState<AiSetupScreen> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final url = ref.read(assistantConfigProvider).value?.ollamaUrl;
      ref
          .read(aiSetupProvider.notifier)
          .select(widget.provider, serverUrl: widget.provider == AiProvider.ollama ? url ?? '' : '');
      setState(() => _ready = true);
    });
  }

  Future<void> _connect() async {
    if (!await ref.read(aiSetupProvider.notifier).connect() || !mounted) return;
    // For results that arrive while the app is in the background (F-AI-13).
    await ref.read(notificationServiceProvider).requestPermission();
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(aiSetupProvider);
    return CalmScaffold(
      top: const TopRow(left: BackLink('Back')),
      bottom: PillButton('Test & connect', onPressed: s.provider == null ? null : _connect, busy: s.busy),
      children: [
        ScreenTitle(widget.provider?.label ?? 'Choose your AI'),
        const SubText('It can log meals from a photo, read files, answer questions and suggest changes.'),
        const SizedBox(height: 18),
        if (_ready) AiSetupForm(choose: widget.provider == null),
      ],
    );
  }
}
