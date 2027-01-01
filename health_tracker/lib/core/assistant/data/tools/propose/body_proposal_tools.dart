import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../utils/exceptions/app_exception.dart';
import '../../../../approvals/domain/proposal_entity.dart';
import '../../../../nutrition/data/nutrition_repo_impl.dart';
import '../../schemas/proposal_schemas.dart';
import '../ai_tool.dart';
import 'propose_tool.dart';

List<AiTool> bodyProposalTools(Ref ref, ProposalCreated? onCreated) => [
  proposeTool(
    ref,
    name: 'propose_body_entry',
    title: 'Propose body entries',
    description: 'Propose body weight (kg) and measurements (cm) for one or more days.',
    kind: ProposalKind.bodyEntry,
    schema: ProposalSchemas.bodyEntry,
    onCreated: onCreated,
  ),
  proposeTool(
    ref,
    name: 'propose_intake_targets',
    title: 'Propose intake targets',
    description: 'Propose daily kcal, protein and (optionally) carbs targets with a short rationale.',
    kind: ProposalKind.intakeTargets,
    schema: ProposalSchemas.intakeTargets,
    onCreated: onCreated,
    prepare: (a) async {
      final now = await ref.read(nutritionRepoProvider).getGoal();
      bool same(String key, double? value) => a[key] is num && (a[key] as num).round() == value?.round();
      if (now != null &&
          same('kcal', now.kcal) &&
          same('protein_g', now.protein) &&
          (a['carbs_g'] == null || same('carbs_g', now.carbs))) {
        throw const ValidationException('These are the current targets already: nothing would change.');
      }
      return a;
    },
  ),
];
