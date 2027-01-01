import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/assistant/domain/ai_task_entity.dart';
import 'package:health_tracker/core/assistant/domain/assistant_config_entity.dart';
import 'package:health_tracker/core/assistant/state/ask_ai_provider.dart';
import 'package:health_tracker/core/assistant/state/assistant_provider.dart';
import 'package:health_tracker/core/nutrition/domain/food_log_entry_entity.dart';
import 'package:health_tracker/core/settings/domain/app_language.dart';
import 'package:health_tracker/l10n/l10n.dart' show L10n;
import 'package:health_tracker/presentation/assistant/ask_ai_screen.dart';
import 'package:health_tracker/presentation/common/widgets/widgets.dart';
import 'package:health_tracker/presentation/food_scan/ask_ai_food_screen.dart';
import 'package:health_tracker/services/android/speech_service.dart';
import 'package:health_tracker/utils/exceptions/app_exception.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';

import '../helpers/fake_speech.dart';
import '../helpers/pump_app.dart';

final class _FakeAsk extends AskAiNotifier {
  static final sent = <AiTask>[];
  @override
  AskState build() => const AskState();
  @override
  Future<List<int>> send(AiTask task) async {
    sent.add(task);
    return const [];
  }
}

void main() {
  late FakeSpeech speech;
  setUp(() {
    speech = FakeSpeech();
    _FakeAsk.sent.clear();
  });

  List<Override> overrides() => [
    speechRecognizerProvider.overrideWithValue(speech),
    assistantConfigProvider.overrideWith((ref) => Stream.value(const AssistantConfig())),
    askAiProvider.overrideWith(_FakeAsk.new),
  ];

  final mic = find.byIcon(CupertinoIcons.mic);
  final micOn = find.byIcon(CupertinoIcons.mic_fill);
  String text(WidgetTester t) => t.widget<TextField>(find.byType(TextField)).controller!.text;
  Future<void> tap(WidgetTester t, Finder f) async {
    await t.tap(f);
    await t.pump();
  }

  Future<void> say(WidgetTester t, String words) async {
    speech.say!(words);
    await t.pump();
  }

  testWidgets('food: words go behind the typed text and can be sent', (t) async {
    await pumpApp(
      t,
      AskAiFoodScreen(meal: Meal.lunch, day: Days.today),
      overrides: overrides(),
    );
    PillButton send() => t.widget(find.widgetWithText(PillButton, 'Estimate'));
    await tap(t, mic);
    expect(micOn, findsOneWidget);
    expect(find.text('Listening …'), findsOneWidget);
    expect(send().onPressed, isNull);
    await say(t, 'two eggs');
    expect(send().onPressed, isNotNull, reason: 'dictated words count as input');
    await say(t, 'two eggs and toast');
    expect(text(t), 'two eggs and toast');

    await tap(t, micOn);
    expect(speech.stops, 1);
    await say(t, 'two eggs and toast with butter');
    expect(text(t), 'two eggs and toast with butter', reason: 'the last words come after the stop');

    await tap(t, mic);
    await say(t, 'and a coffee');
    expect(text(t), 'two eggs and toast with butter and a coffee');
    speech.end!(null);
    await t.pump();
    expect(micOn, findsNothing);
  });

  testWidgets('typing ends the dictation and is not overwritten', (t) async {
    await pumpApp(t, const AskAiScreen(), overrides: overrides());
    await tap(t, mic);
    await say(t, 'how is my');
    await t.enterText(find.byType(TextField), 'how is my squat');
    await t.pump();
    expect(speech.cancels, 1);
    expect(micOn, findsNothing);
    await say(t, 'how is my bench');
    expect(text(t), 'how is my squat');
  });

  testWidgets('sending ends the dictation, and late words stay out of the empty field', (t) async {
    await pumpApp(t, const AskAiScreen(), overrides: overrides());
    await tap(t, mic);
    await say(t, 'how is my bench going');
    await tap(t, find.text('↑'));
    expect(_FakeAsk.sent.single.instruction, 'how is my bench going');
    expect(speech.cancels, 1);
    await say(t, 'how is my bench going today');
    expect(text(t), isEmpty);
  });

  testWidgets('leaving the screen turns the microphone off', (t) async {
    await pumpApp(t, const AskAiScreen(), overrides: overrides());
    await tap(t, mic);
    await t.pumpWidget(const SizedBox());
    await t.pump();
    expect(speech.cancels, 1);
    speech.say!('too late');
  });

  testWidgets('the workout request sheet has it, other prompts do not; errors show in the sheet', (t) async {
    for (final on in [true, false]) {
      await pumpApp(
        t,
        Builder(
          builder: (c) => TextButton(
            onPressed: () => promptText(c, title: 'T', maxLines: 3, dictation: on),
            child: const Text('open'),
          ),
        ),
        overrides: overrides(),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      expect(mic, on ? findsOneWidget : findsNothing);
      if (!on) continue;
      speech.refuse = const SpeechException('x', code: ErrorCode.micDenied);
      await tap(t, mic);
      await t.pump();
      expect(find.textContaining('may not use the microphone').hitTestable(), findsOneWidget);
      expect(micOn, findsNothing);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('listens in the language of the app, with the region of the phone', (t) async {
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    for (final (phone, app, want) in [
      (const [Locale('de', 'AT')], AppLanguage.de, 'de-AT'),
      (const [Locale('de', 'AT')], AppLanguage.fr, 'fr-FR'),
      (const [Locale('en', 'US'), Locale('es', 'MX')], AppLanguage.es, 'es-MX'),
      (const [Locale('de', 'DE')], AppLanguage.en, 'en-GB'),
      (const [Locale('it')], AppLanguage.it, 'it-IT'),
    ]) {
      t.platformDispatcher.localesTestValue = phone;
      await pumpApp(t, const AskAiScreen(), overrides: overrides(), language: app);
      expect(L10n.language, app);
      await tap(t, mic);
      expect(speech.locale, want);
      await t.pumpWidget(const SizedBox());
      await t.pump();
    }
  });
}
