import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/assistant/domain/ai_client.dart';
import '../../../utils/exceptions/app_exception.dart';

/// Shared part of all conversations: a history in the provider's own format that only grows on success.
abstract base class BaseConversation implements AiConversation {
  final List<Map<String, dynamic>> _history = [];
  final _cancel = CancelToken();

  /// The user's message in the provider's format.
  List<Map<String, dynamic>> userItems(String text, List<AiAttachment> attachments);
  List<Map<String, dynamic>> toolItems(List<AiToolOutput> outputs);

  /// Sends [items] (the whole history). Returns what to append to the history, and the answer.
  Future<(List<Map<String, dynamic>>, AiTurn)> request(List<Map<String, dynamic>> items, CancelToken cancel);

  @override
  Future<AiTurn> send(String text, {List<AiAttachment> attachments = const []}) =>
      _exchange(userItems(text, attachments));

  @override
  Future<AiTurn> sendToolOutputs(List<AiToolOutput> outputs) => _exchange(toolItems(outputs));

  Future<AiTurn> _exchange(List<Map<String, dynamic>> added) async {
    if (_cancel.isCancelled) throw const AiException('Cancelled.', code: ErrorCode.cancelled);
    final (answer, turn) = await request([..._history, ...added], _cancel);
    _history
      ..addAll(added)
      ..addAll(answer);
    return turn;
  }

  @override
  int get mark => _history.length;

  @override
  void rewind(int mark) => _history.length = mark;

  @override
  void cancel() => _cancel.cancel();

  /// Tool arguments as an object; some providers send a JSON string. Null when they are neither.
  static Map<String, dynamic>? args(Object? raw) {
    if (raw is Map) return raw.cast<String, dynamic>();
    if (raw is! String) return null;
    if (raw.trim().isEmpty) return {};
    try {
      final j = jsonDecode(raw);
      return j is Map ? j.cast<String, dynamic>() : null;
    } on FormatException {
      return null;
    }
  }

  static String outputText(AiToolOutput o) => o.result.isError ? 'Error: ${o.result.text}' : o.result.text;

  static String dataUrl(AiAttachment a) => 'data:${a.mimeType};base64,${base64Encode(a.bytes)}';

  static const cutOff = AiException('The answer was too long and got cut off.', code: ErrorCode.cutOff);
}

/// Upper limit of one answer, including the model's thinking.
const aiMaxOutputTokens = 16000;
