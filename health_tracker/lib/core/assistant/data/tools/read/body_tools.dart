import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../utils/extensions/date_ext.dart';
import '../../../../body/data/body_repo_impl.dart';
import '../../../domain/data_access_policy_entity.dart';
import '../../../domain/tool_call_log_entity.dart';
import '../mcp_tool.dart';

List<McpTool> bodyTools(Ref ref) => [
  McpTool(
    name: 'get_body_entries',
    title: 'Get body entries',
    description: 'Body weight and measurements (kg / cm) in a date range (default: last 90 days).',
    kind: ToolKind.read,
    category: DataCategory.body,
    inputSchema: Args.rangeSchema,
    run: (a) async {
      final to = (Args.date(a, 'to') ?? Days.today).dateOnly;
      final from = (Args.date(a, 'from') ?? to.addDays(-90)).dateOnly;
      return {'entries': (await ref.read(bodyRepoProvider).getRange(from, to)).map((e) => e.toJson()).toList()};
    },
  ),
];
