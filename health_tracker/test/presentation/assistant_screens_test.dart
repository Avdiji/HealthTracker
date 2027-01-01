import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/state/pending_proposals_provider.dart';
import 'package:health_tracker/core/assistant/domain/ai_provider_entity.dart';
import 'package:health_tracker/core/assistant/domain/ai_task_entity.dart';
import 'package:health_tracker/core/assistant/domain/assistant_config_entity.dart';
import 'package:health_tracker/core/assistant/domain/data_access_policy_entity.dart';
import 'package:health_tracker/core/assistant/state/ask_ai_provider.dart';
import 'package:health_tracker/core/assistant/state/assistant_provider.dart';
import 'package:health_tracker/core/assistant/state/data_access_provider.dart';
import 'package:health_tracker/core/body/state/body_provider.dart';
import 'package:health_tracker/core/imports/domain/import_kind.dart';
import 'package:health_tracker/core/nutrition/state/nutrition_goal_provider.dart';
import 'package:health_tracker/core/settings/state/profile_provider.dart';
import 'package:health_tracker/core/training_check/domain/training_check_entity.dart';
import 'package:health_tracker/core/training_check/state/training_check_provider.dart';
import 'package:health_tracker/l10n/l10n.dart';
import 'package:health_tracker/presentation/assistant/ask_ai_screen.dart';
import 'package:health_tracker/presentation/assistant/assistant_settings_screen.dart';
import 'package:health_tracker/presentation/onboarding/onboarding_screen.dart';
import 'package:health_tracker/presentation/settings/me_screen.dart';
import 'package:health_tracker/services/files/attachment_loader.dart';
import 'package:health_tracker/services/files/file_service.dart';
import 'package:health_tracker/utils/exceptions/app_exception.dart';

import '../helpers/pump_app.dart';

final class _Files implements FileService {
  @override
  Future<ImportSource?> pickOne() async =>
      const ImportSource(name: 'plan.pdf', path: '/tmp/plan.pdf', mimeType: 'application/pdf');
  @override
  Future<bool> saveText(String fileName, String content, {String mimeType = ''}) async => true;
}

final class _Loader implements AttachmentLoader {
  const _Loader({this.ok = true});
  final bool ok;
  @override
  Future<LoadedFile> load(String path, {String? name}) async =>
      ok ? const LoadedFile(text: 'x') : throw const ImportException('Not readable', code: ErrorCode.fileUnreadable);
  @override
  Future<LoadedFile> prepare(Uint8List bytes, String name) => load(name);
}

final class _FakeAsk extends AskAiNotifier {
  static final sent = <AiTask>[];
  @override
  Future<List<int>> send(AiTask task) async {
    sent.add(task);
    return const [];
  }
}

void main() {
  const cfg = AssistantConfig(
    provider: AiProvider.claude,
    models: {AiProvider.claude: 'model-a', AiProvider.ollama: 'model-b'},
    ollamaUrl: 'http://10.0.0.2:11434',
  );
  final ai = [
    assistantConfigProvider.overrideWith((ref) => Stream.value(cfg)),
    trainingCheckProvider.overrideWith((ref) => Stream.value(const TrainingCheck())),
    dataAccessPolicyProvider.overrideWith((ref) => Stream.value(const DataAccessPolicy())),
  ];

  testWidgets('Ask AI opens with examples that fill the input', (t) async {
    await pumpApp(t, const AskAiScreen(), overrides: ai);
    await t.pump();
    expect(find.text('Claude'), findsOneWidget);
    await t.tap(find.text('Which exercise am I stalling on?'));
    await t.pump();
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text, 'Which exercise am I stalling on?');
  });

  for (final ok in [true, false]) {
    testWidgets('Ask AI: a ${ok ? 'file is sent with the question' : 'file the AI can not read is refused at once'}', (
      t,
    ) async {
      _FakeAsk.sent.clear();
      await pumpApp(
        t,
        const AskAiScreen(),
        overrides: [
          ...ai,
          askAiProvider.overrideWith(_FakeAsk.new),
          fileServiceProvider.overrideWithValue(_Files()),
          attachmentLoaderProvider.overrideWithValue(_Loader(ok: ok)),
        ],
      );
      await t.enterText(find.byType(TextField), 'Add this plan');
      await t.tap(find.text('＋'));
      await t.pumpAndSettle();
      await t.tap(find.text('Choose a file'));
      await t.pumpAndSettle();
      expect(find.text('plan.pdf'), ok ? findsOneWidget : findsNothing);
      expect(find.text(l10n.errFileUnreadable), ok ? findsNothing : findsOneWidget);
      if (!ok) return;
      await t.tap(find.text('↑'));
      await t.pumpAndSettle();
      final task = _FakeAsk.sent.single;
      expect((task.instruction, task.filePath, task.fileName), ('Add this plan', '/tmp/plan.pdf', 'plan.pdf'));
    });
  }

  testWidgets('settings list every provider and only offer details of the active one', (t) async {
    await pumpApp(t, const AssistantSettingsScreen(), overrides: ai);
    await t.pump();
    for (final p in AiProvider.values) {
      expect(find.text(p.label), findsWidgets);
    }
    expect(find.text('Not set up'), findsNWidgets(2));
    expect(find.text('Remove Claude'), findsOneWidget);
    expect(find.text('Remove Ollama'), findsNothing);
  });

  testWidgets('Me shows the active AI, or how to set one up', (t) async {
    final empty = [
      profileProvider.overrideWith((ref) => Stream.value(null)),
      latestWeightProvider.overrideWithValue(null),
      nutritionGoalProvider.overrideWith((ref) => Stream.value(null)),
      pendingProposalsProvider.overrideWith((ref) => Stream.value(const [])),
    ];
    await pumpApp(t, const MeScreen(), overrides: [...ai, ...empty]);
    await t.pump();
    expect(find.text('Claude · model-a'), findsOneWidget);
    expect(find.text('Ask AI'), findsOneWidget);
  });

  testWidgets('onboarding ends with the choice of an AI; none is needed', (t) async {
    await pumpApp(t, const OnboardingScreen());
    for (var i = 0; i < 4; i++) {
      await t.tap(find.text('Next'));
      await t.pumpAndSettle();
    }
    expect(find.text('Start tracking'), findsOneWidget);
    await t.tap(find.text('Mistral'));
    await t.pumpAndSettle();
    expect(find.text('Test key & start'), findsOneWidget);
    await t.tap(find.text('Test key & start'));
    await t.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget, reason: 'an empty key is an error, not a start');
  });
}
