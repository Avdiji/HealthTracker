import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/assistant/data/assistant_repo_impl.dart';
import 'package:health_tracker/core/assistant/domain/ai_client.dart';
import 'package:health_tracker/core/assistant/domain/ai_provider_entity.dart';
import 'package:health_tracker/core/assistant/domain/ai_task_entity.dart';
import 'package:health_tracker/core/assistant/domain/assistant_config_entity.dart';
import 'package:health_tracker/core/assistant/domain/assistant_usecases.dart';
import 'package:health_tracker/core/assistant/state/ask_ai_provider.dart';
import 'package:health_tracker/core/assistant/state/assistant_provider.dart';
import 'package:health_tracker/services/client/ai/ai_client_factory.dart';
import 'package:health_tracker/services/db/app_database.dart';
import 'package:health_tracker/services/storage/secure_storage_service.dart';
import 'package:health_tracker/utils/exceptions/app_exception.dart';

import '../helpers/fake_ai.dart';
import '../helpers/test_container.dart';

const _meal = AiToolCall(
  id: '1',
  name: 'propose_meal_log',
  args: {
    'meal': 'lunch',
    'dishes': [
      {'name': 'Soup', 'kcal': 300},
    ],
  },
);

void main() {
  (FakeAi, FakeSecureStorage, ProviderContainer, AppDatabase) boot(List<Object> script) {
    final ai = FakeAi(script);
    final keys = FakeSecureStorage();
    final (c, db) = testContainer(
      overrides: [aiClientFactoryProvider.overrideWithValue(ai), secureStorageProvider.overrideWithValue(keys)],
    );
    addTearDown(() => disposeAll(c, db));
    return (ai, keys, c, db);
  }

  group('setup', () {
    test('a working key is stored and the provider becomes active', () async {
      final (ai, keys, c, _) = boot([const AiTurn(text: 'OK')]);
      await c.read(connectProviderProvider)(AiProvider.mistral, apiKey: ' key ');
      expect(ai.credentials!.apiKey, 'key');
      expect(keys.keys, {'mistral': 'key'});
      final cfg = await c.read(assistantRepoProvider).getConfig();
      expect((cfg.provider, cfg.model, cfg.isReady), (AiProvider.mistral, 'fake-1', true));
    });

    test('a key that does not work changes nothing', () async {
      final (_, keys, c, _) = boot([const AuthException('no')]);
      await setUpFakeAi(c.read(assistantRepoProvider));
      await expectLater(
        c.read(connectProviderProvider)(AiProvider.openai, apiKey: 'bad'),
        throwsA(isA<AuthException>()),
      );
      expect(keys.keys, {'claude': 'k'});
      expect((await c.read(assistantRepoProvider).getConfig()).provider, AiProvider.claude);
      await expectLater(
        c.read(connectProviderProvider)(AiProvider.openai, apiKey: 'sk-ä b'),
        throwsA(isA<ValidationException>().having((e) => e.message, 'message', isNot(contains('sk-')))),
      );
    });

    test('switching keeps every key; removing the active one turns AI off', () async {
      final (_, keys, c, _) = boot([const AiTurn(text: 'OK')]);
      final repo = c.read(assistantRepoProvider);
      await setUpFakeAi(repo);
      await c.read(connectProviderProvider)(AiProvider.ollama, serverUrl: '10.0.0.2:11434/');
      expect((await repo.getConfig()).ollamaUrl, 'http://10.0.0.2:11434');
      await c.read(activateProviderProvider)(AiProvider.claude);
      expect((await repo.getConfig()).model, 'fake-1');
      await c.read(forgetProviderProvider)(AiProvider.claude);
      final cfg = await repo.getConfig();
      expect((cfg.isReady, cfg.isSetUp(AiProvider.ollama)), (false, true));
      expect(keys.keys, isEmpty);
    });

    test('settings of the old Claude relay read as off', () {
      final cfg = AssistantConfig.fromJson(const {'relay_url': 'https://x', 'device_id': 'd', 'enabled': true});
      expect(cfg.isReady, isFalse);
    });

    test('server addresses', () {
      expect(normalizeServerUrl('nas:11434'), 'http://nas:11434');
      expect(normalizeServerUrl('ollama.com'), 'https://ollama.com');
      expect(normalizeServerUrl('https://ollama.com/api/'), 'https://ollama.com');
      expect(() => normalizeServerUrl('ftp://x'), throwsA(isA<ValidationException>()));
    });
  });

  group('asking', () {
    const task = AiTask(instruction: 'log soup', label: 'Soup');

    test('runs tools until there is an answer; the result is only a proposal', () async {
      final (ai, _, c, db) = boot([
        const AiTurn(
          calls: [AiToolCall(id: '0', name: 'get_nutrition_log', args: {})],
        ),
        const AiTurn(calls: [_meal], inputTokens: 10),
        const AiTurn(text: 'Ready for review.', inputTokens: 5, outputTokens: 3),
      ]);
      await setUpFakeAi(c.read(assistantRepoProvider));
      c.listen(askAiProvider, (_, _) {});
      final ids = await c.read(askAiProvider.notifier).send(task);
      expect(c.read(askAiProvider).error, isNull);
      expect(ids, hasLength(1));
      final s = c.read(askAiProvider);
      expect(s.busy, isFalse);
      expect(s.messages.map((m) => m.text), ['Soup', 'Ready for review.']);
      expect(s.messages.last.proposalIds, ids);
      expect(ai.outputs.every((o) => !o.result.isError), isTrue);
      expect(await db.select(db.foodLog).get(), isEmpty);
      final log = await db.select(db.toolCalls).get();
      expect(log.last.message, '15 tokens in, 3 out');
    });

    test('a failed request can be repeated without a second question', () async {
      final (ai, _, c, _) = boot([const NetworkException('offline'), const AiTurn(text: 'Hi')]);
      await setUpFakeAi(c.read(assistantRepoProvider));
      c.listen(askAiProvider, (_, _) {});
      await c.read(askAiProvider.notifier).send(task);
      final failed = c.read(askAiProvider);
      expect('${failed.error}', 'offline');
      expect(failed.failed, same(task));
      await c.read(askAiProvider.notifier).send(failed.failed!);
      final s = c.read(askAiProvider);
      expect(s.messages.map((m) => m.text), ['Soup', 'Hi']);
      expect(s.error, isNull);
      expect(ai.sent, hasLength(2));
    });

    test('bad arguments go back to the model, and endless tool calls are stopped', () async {
      final (ai, _, c, _) = boot([
        for (var i = 0; i <= RunAssistantUseCase.maxRounds; i++)
          const AiTurn(
            calls: [AiToolCall(id: '0', name: 'get_profile', args: null)],
          ),
      ]);
      await setUpFakeAi(c.read(assistantRepoProvider));
      c.listen(askAiProvider, (_, _) {});
      await c.read(askAiProvider.notifier).send(task);
      expect(ai.outputs, hasLength(RunAssistantUseCase.maxRounds));
      expect(ai.outputs.first.result.isError, isTrue);
      expect('${c.read(askAiProvider).error}', contains('too many steps'));
    });
  });

  test('the meal instruction carries the description, with and without a photo', () {
    const p = {'meal': 'lunch', 'description': 'a latte'};
    expect(aiTaskInstruction(AiTaskKind.mealText, p), allOf(contains('"a latte"'), contains('no photo')));
    final photo = aiTaskInstruction(AiTaskKind.mealPhoto, p);
    expect(photo, allOf(contains('"a latte"'), isNot(contains('no photo'))));
    expect(aiTaskInstruction(AiTaskKind.mealPhoto, const {'meal': 'lunch'}), isNot(contains('my words')));
    expect(aiTaskInstruction(AiTaskKind.nutritionLabel, p), allOf(contains('"a latte"'), contains('lunch')));
  });
}
