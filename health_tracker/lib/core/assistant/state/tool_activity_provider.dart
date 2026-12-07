import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/assistant_repo_impl.dart';
import '../domain/tool_call_log_entity.dart';

final toolActivityProvider = StreamProvider<List<ToolCallLog>>((ref) => ref.watch(assistantRepoProvider).watchLog());
final clearToolLogProvider = Provider((ref) => ref.watch(assistantRepoProvider).clearLog);
