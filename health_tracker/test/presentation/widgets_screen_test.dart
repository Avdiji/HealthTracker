import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/assistant/domain/assistant_config_entity.dart';
import 'package:health_tracker/core/assistant/state/assistant_provider.dart';
import 'package:health_tracker/core/home_widgets/domain/home_widget_entity.dart';
import 'package:health_tracker/core/nutrition/domain/food_log_entry_entity.dart';
import 'package:health_tracker/core/settings/domain/app_language.dart';
import 'package:health_tracker/presentation/food_scan/ask_ai_food_screen.dart';
import 'package:health_tracker/presentation/settings/widgets_screen.dart';
import 'package:health_tracker/services/android/speech_service.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';

import '../helpers/fake_speech.dart';
import '../helpers/pump_app.dart';

void main() {
  const channel = MethodChannel('app.healthtracker/widgets');
  final calls = <MethodCall>[];

  void phone({required bool canPin}) {
    calls.clear();
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(channel, (c) async {
        calls.add(c);
        return switch (c.method) {
          'canPin' => canPin,
          'pin' => true,
          _ => null,
        };
      });
    addTearDown(() => m.setMockMethodCallHandler(channel, null));
  }

  testWidgets('every widget can be added, the sets first', (t) async {
    phone(canPin: true);
    await pumpApp(t, const WidgetsScreen());
    final previews = [for (final c in calls.where((c) => c.method == 'preview')) (c.arguments as Map)['kind']];
    expect(previews.toSet(), {for (final k in HomeWidgetKind.values) k.name});
    await t.tap(find.text('Add').first);
    await t.pumpAndSettle();
    expect((calls.last.method, (calls.last.arguments as Map)['kind']), ('pin', 'daySet'));
  });

  testWidgets('a launcher that can not add widgets gets an explanation', (t) async {
    phone(canPin: false);
    await pumpApp(t, const WidgetsScreen());
    expect(find.text('Add'), findsNothing);
  });

  for (final l in AppLanguage.values) {
    testWidgets('fits in ${l.name}', (t) async {
      phone(canPin: true);
      await pumpApp(t, const WidgetsScreen(), language: l);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('the microphone of a widget starts listening, but sends nothing', (t) async {
    final speech = FakeSpeech();
    await pumpApp(
      t,
      AskAiFoodScreen(meal: Meal.lunch, day: Days.today, start: AskAiFoodStart.dictation),
      overrides: [
        speechRecognizerProvider.overrideWithValue(speech),
        assistantConfigProvider.overrideWith((ref) => Stream.value(const AssistantConfig())),
      ],
    );
    expect(find.byIcon(CupertinoIcons.mic_fill), findsOneWidget);
    speech.say!('two eggs');
    await t.pump();
    expect(find.text('two eggs'), findsOneWidget);
  });
}
