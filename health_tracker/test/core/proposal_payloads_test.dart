import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/domain/proposal_entity.dart';
import 'package:health_tracker/core/approvals/domain/proposal_payloads.dart';
import 'package:health_tracker/utils/exceptions/app_exception.dart';

void main() {
  test('a meal is a list of dishes with totals; ingredients stay text', () {
    final p = ProposalPayloads.normalize(ProposalKind.mealLog, {
      'meal': 'lunch',
      'dishes': [
        {
          'name': 'Chicken rice bowl',
          'grams': 450,
          'kcal': 640,
          'protein_g': 42,
          'ingredients': ['rice', 'chicken', 'teriyaki sauce'],
        },
        {'name': 'Cola', 'kcal': 140},
      ],
    });
    final dishes = (p['dishes'] as List).cast<Map<String, dynamic>>();
    expect(dishes, hasLength(2));
    expect(dishes[0]['kcal'], 640);
    expect(dishes[0]['ingredients'], 'rice, chicken, teriyaki sauce');
    expect(dishes[1]['grams'], isNull);
    expect(dishes[1]['protein_g'], 0);
  });

  test('older "items" with per-100 g values are read as dishes', () {
    final p = ProposalPayloads.normalize(ProposalKind.mealLog, {
      'meal': 'dinner',
      'items': [
        {'name': 'Rice', 'grams': 200, 'kcal_per_100g': 130, 'protein_per_100g': 2.7},
      ],
    });
    final d = (p['dishes'] as List).single as Map;
    expect(d['kcal'], 260);
    expect(d['protein_g'], closeTo(5.4, 1e-9));
  });

  test('only the user can mark a dish "save for later"', () {
    final raw = {
      'meal': 'lunch',
      'dishes': [
        {'name': 'Bowl', 'kcal': 500, 'save': true},
      ],
    };
    Map<String, dynamic> dish(Map<String, dynamic> p) => ((p['dishes'] as List).single as Map).cast();
    expect(dish(ProposalPayloads.normalize(ProposalKind.mealLog, raw))['save'], isFalse);
    expect(dish(ProposalPayloads.normalize(ProposalKind.mealLog, raw, byUser: true))['save'], isTrue);
  });

  test('invalid payloads are rejected with a readable message', () {
    expect(
      () => ProposalPayloads.normalize(ProposalKind.mealLog, {'meal': 'brunch', 'dishes': []}),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => ProposalPayloads.normalize(ProposalKind.mealLog, {
        'meal': 'lunch',
        'dishes': [
          {'name': 'No energy'},
        ],
      }),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => ProposalPayloads.normalize(ProposalKind.intakeTargets, {'kcal': 100, 'protein_g': 50}),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => ProposalPayloads.normalize(ProposalKind.workout, {'name': 'W', 'exercises': []}),
      throwsA(isA<ValidationException>()),
    );
  });
}
