import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/proposal_entity.dart';
import '../domain/proposal_payloads.dart';

/// Editable working copy of one proposal's payload (F-AP-02). Nothing is stored until approval.
final class ProposalReviewNotifier extends Notifier<Map<String, dynamic>> {
  @override
  Map<String, dynamic> build() => const {};

  ProposalKind? _kind;
  String _loaded = '';

  /// Whether the user changed anything since it was loaded.
  bool get isEdited => state.isNotEmpty && jsonEncode(state) != _loaded;

  void load(ProposalKind kind, Map<String, dynamic> payload) {
    _kind = kind;
    _loaded = jsonEncode(payload);
    state = (jsonDecode(_loaded) as Map).cast<String, dynamic>(); // deep copy
  }

  void replace(Map<String, dynamic> payload) => state = payload;

  void setField(String key, Object? value) => state = {...state, key: value};

  List<Map<String, dynamic>> _list(String key) => [
    for (final e in state[key] as List) (e as Map).cast<String, dynamic>(),
  ];

  void setItemField(String listKey, int index, String key, Object? value) {
    final l = _list(listKey);
    l[index] = {...l[index], key: value};
    state = {...state, listKey: l};
  }

  void setItem(String listKey, int index, Map<String, dynamic> item) {
    final l = _list(listKey);
    l[index] = item;
    state = {...state, listKey: l};
  }

  void toggleItem(String listKey, int index) {
    final l = _list(listKey);
    l[index] = {...l[index], 'include': l[index]['include'] == false};
    state = {...state, listKey: l};
  }

  /// Validates the working copy; returns the error or null.
  Object? validate() {
    try {
      ProposalPayloads.normalize(_kind!, state);
      return null;
    } catch (e) {
      return e;
    }
  }
}

final proposalReviewProvider = NotifierProvider.autoDispose<ProposalReviewNotifier, Map<String, dynamic>>(
  ProposalReviewNotifier.new,
);
