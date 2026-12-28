import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/domain/proposal_entity.dart';
import 'package:health_tracker/core/approvals/state/pending_proposals_provider.dart';
import 'package:health_tracker/core/assistant/domain/ai_provider_entity.dart';
import 'package:health_tracker/core/assistant/domain/ai_task_entity.dart';
import 'package:health_tracker/core/assistant/domain/assistant_config_entity.dart';
import 'package:health_tracker/core/assistant/state/ask_ai_provider.dart';
import 'package:health_tracker/core/assistant/state/assistant_provider.dart';
import 'package:health_tracker/core/nutrition/domain/food_log_entry_entity.dart';
import 'package:health_tracker/presentation/approvals/proposal_review_screen.dart';
import 'package:health_tracker/presentation/assistant/ai_setup_form.dart';
import 'package:health_tracker/presentation/common/widgets/widgets.dart';
import 'package:health_tracker/presentation/food_scan/ask_ai_food_screen.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';

import '../helpers/pump_app.dart';

final class _FakeAsk extends AskAiNotifier {
  static final sent = <AiTask>[];
  @override
  AskState build() => const AskState();
  @override
  Future<List<int>> send(AiTask task) async {
    sent.add(task);
    return const [1];
  }
}

void main() {
  const cfg = AssistantConfig(provider: AiProvider.claude, models: {AiProvider.claude: 'm'});

  testWidgets('a description alone is enough, and one proposal opens in its review', (t) async {
    _FakeAsk.sent.clear();
    final proposal = Proposal(
      id: 1,
      kind: ProposalKind.mealLog,
      payload: const {
        'day': '2026-12-28',
        'time': null,
        'meal': 'lunch',
        'dishes': [
          {'name': 'Eggs', 'grams': null, 'kcal': 300, 'protein_g': 20, 'carbs_g': 5, 'fat_g': 10, 'ingredients': ''},
        ],
      },
      title: 'Lunch · Eggs',
      origin: 'propose_meal_log',
      createdAt: DateTime(2026, 12, 28),
    );
    await pumpApp(
      t,
      AskAiFoodScreen(meal: Meal.lunch, day: Days.today),
      overrides: [
        assistantConfigProvider.overrideWith((ref) => Stream.value(cfg)),
        assistantAvailableProvider.overrideWithValue(true),
        askAiProvider.overrideWith(_FakeAsk.new),
        proposalByIdProvider.overrideWith((ref, id) => Stream.value(proposal)),
      ],
    );
    PillButton send() => t.widget(find.widgetWithText(PillButton, 'Estimate'));
    expect(send().onPressed, isNull, reason: 'nothing to send yet');

    await t.enterText(find.byType(TextField), '2 eggs and toast');
    await t.pump();
    send().onPressed!();
    await t.pumpAndSettle();
    expect(_FakeAsk.sent.single.filePath, isNull);
    expect(_FakeAsk.sent.single.instruction, allOf(contains('2 eggs and toast'), contains('lunch')));
    expect(find.byType(ProposalReviewScreen), findsOneWidget);
    expect(find.text('Eggs'), findsOneWidget);
  });

  testWidgets('a nutrition label still needs its photo', (t) async {
    await pumpApp(t, AskAiFoodScreen(meal: Meal.lunch, day: Days.today, initialText: 'half the pack'));
    PillButton send() => t.widget(find.widgetWithText(PillButton, 'Estimate'));
    expect(send().onPressed, isNotNull);
    await t.tap(find.text('Nutrition label'));
    await t.pump();
    expect(send().onPressed, isNull);
  });

  testWidgets('a deletion shows what goes with it and asks again', (t) async {
    final proposal = Proposal(
      id: 2,
      kind: ProposalKind.delete,
      payload: const {
        'items': [
          {
            'include': true,
            'type': 'exercise',
            'id': 1,
            'label': 'Squat',
            'detail': 'Exercise',
            'effect': 'Also deletes 3 logged sets.',
            'before': {'id': 1, 'name': 'Squat'},
          },
        ],
      },
      title: 'Delete Squat',
      origin: 'propose_delete',
      createdAt: DateTime(2026, 12, 28),
    );
    await pumpApp(
      t,
      const ProposalReviewScreen(id: 2),
      overrides: [proposalByIdProvider.overrideWith((ref, id) => Stream.value(proposal))],
    );
    expect(find.text('Also deletes 3 logged sets.'), findsOneWidget);
    await t.tap(find.widgetWithText(PillButton, 'Delete'));
    await t.pumpAndSettle();
    expect(find.text('Delete Squat?'), findsOneWidget);
  });

  testWidgets('the setup asks for a key, and for a server with Ollama', (t) async {
    await pumpApp(t, const Consumer(builder: _form));
    expect(find.byType(TextField), findsNothing, reason: 'no AI is the default');
    await t.tap(find.text('ChatGPT'));
    await t.pumpAndSettle();
    expect(find.text('ChatGPT API key'), findsOneWidget);
    expect(t.widget<TextField>(find.byType(TextField)).obscureText, isTrue);
    await t.tap(find.text('Ollama'));
    await t.pumpAndSettle();
    expect(find.text('Server address'), findsOneWidget);
  });
}

Widget _form(BuildContext context, WidgetRef ref, Widget? child) =>
    const SingleChildScrollView(child: AiSetupForm(offerNone: true));
