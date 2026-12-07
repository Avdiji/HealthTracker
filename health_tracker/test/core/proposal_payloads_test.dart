import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/domain/proposal_entity.dart';
import 'package:health_tracker/core/approvals/domain/proposal_payloads.dart';
import 'package:health_tracker/utils/exceptions/app_exception.dart';

void main() {
  test('meal items accept totals and convert them to per 100 g', () {
    final p = ProposalPayloads.normalize(ProposalKind.mealLog, {
      'meal': 'lunch',
      'items': [
        {'name': 'Rice', 'grams': 200, 'kcal': 260, 'protein_g': 5.4},
      ],
    });
    final item = (p['items'] as List).first as Map;
    expect(item['kcal_per_100g'], 130);
    expect(item['protein_per_100g'], closeTo(2.7, 1e-9));
    expect(ProposalPayloads.itemKcal(item.cast()), 260);
  });

  test('invalid payloads are rejected with a readable message', () {
    expect(
      () => ProposalPayloads.normalize(ProposalKind.mealLog, {'meal': 'brunch', 'items': []}),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => ProposalPayloads.normalize(ProposalKind.intakeTargets, {'kcal': 100, 'protein_g': 50}),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => ProposalPayloads.normalize(ProposalKind.plan, {
        'name': 'P',
        'days': [
          {'weekday': 9, 'workout': 'A'},
        ],
      }),
      throwsA(isA<ValidationException>()),
    );
  });
}
