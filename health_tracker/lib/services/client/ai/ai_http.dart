import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../utils/exceptions/app_exception.dart';

/// JSON over HTTP for the AI providers: retries short outages and turns errors into readable messages.
/// Neither the key nor the request body ever ends up in a message.
final class AiHttp {
  AiHttp({
    required this.provider,
    required String baseUrl,
    Map<String, String> headers = const {},
    Dio? dio,
    this.retryDelays = const [Duration(seconds: 2), Duration(seconds: 6)],
  }) : _dio = dio ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: baseUrl,
      headers: headers,
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(minutes: 3),
      // Answers are not streamed; a home server can take minutes.
      receiveTimeout: const Duration(minutes: 10),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    );
  }

  final String provider;
  final Dio _dio;
  final List<Duration> retryDelays;

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) =>
      _run(() => _dio.get<Object?>(path, queryParameters: query));

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body, {CancelToken? cancel}) => _run(
    () => _dio.post<Object?>(path, data: body, cancelToken: cancel),
    cancel: cancel,
  );

  Future<Map<String, dynamic>> _run(Future<Response<Object?>> Function() request, {CancelToken? cancel}) async {
    for (var attempt = 0; ; attempt++) {
      try {
        final data = (await request()).data;
        if (data is Map) return data.cast<String, dynamic>();
        throw AiException(
          '$provider sent an answer the app can\'t read.',
          code: ErrorCode.answerUnreadable,
          args: [provider],
        );
      } on DioException catch (e) {
        if (e.type == DioExceptionType.cancel) throw const AiException('Cancelled.', code: ErrorCode.cancelled);
        final status = e.response?.statusCode;
        final message = _message(e.response?.data);
        final busy = status == 429 || (status != null && status >= 500);
        if (busy && !_noCredit(status, message) && attempt < retryDelays.length) {
          await Future<void>.delayed(retryDelays[attempt]);
          if (cancel?.isCancelled ?? false) throw const AiException('Cancelled.', code: ErrorCode.cancelled);
          continue;
        }
        throw _error(e, status, message);
      }
    }
  }

  AppException _error(DioException e, int? status, String message) {
    if (status == null) {
      return e.type == DioExceptionType.receiveTimeout
          ? NetworkException('$provider took too long to answer.', code: ErrorCode.timeout, args: [provider])
          : NetworkException('$provider is not reachable.', code: ErrorCode.unreachable, args: [provider]);
    }
    if (_noCredit(status, message)) {
      return AiException('Your $provider account has no credit left.', code: ErrorCode.noCredit, args: [provider]);
    }
    return switch (status) {
      401 => AuthException('$provider did not accept the API key.', code: ErrorCode.keyRejected, args: [provider]),
      403 => AuthException('Key not allowed. $message', code: ErrorCode.keyForbidden, args: [message]),
      404 => AiException('Unknown model. $message', code: ErrorCode.modelUnknown, args: [provider, message]),
      413 => AiException('File too large for $provider.', code: ErrorCode.fileTooLargeFor, args: [provider]),
      429 => AiException('$provider limits requests.', code: ErrorCode.rateLimited, args: [provider]),
      >= 500 => AiException('$provider has problems.', code: ErrorCode.providerDown, args: [provider]),
      _ => AiException('$provider refused: $message', code: ErrorCode.refused, args: [provider, message]),
    };
  }

  static bool _noCredit(int? status, String message) {
    final m = message.toLowerCase();
    return status == 402 || m.contains('insufficient_quota') || m.contains('credit balance') || m.contains('billing');
  }

  /// Providers use `{error: {message, code}}`, `{error: "…"}`, `{message: …}` or `{detail: …}`.
  static String _message(Object? data) {
    var d = data;
    if (d is String) {
      try {
        d = jsonDecode(d);
      } on FormatException {
        return '';
      }
    }
    if (d is! Map) return '';
    final err = d['error'];
    final text = err is Map
        ? [err['message'], err['code']].whereType<String>().join(' · ')
        : (err ?? d['message'] ?? d['detail'] ?? '').toString();
    return text.length > 300 ? '${text.substring(0, 300)}…' : text;
  }
}
