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
        throw AiException('$provider sent an answer the app can\'t read. Check the server address.');
      } on DioException catch (e) {
        if (e.type == DioExceptionType.cancel) throw const AiException('Cancelled.');
        final status = e.response?.statusCode;
        final message = _message(e.response?.data);
        final busy = status == 429 || (status != null && status >= 500);
        if (busy && !_noCredit(status, message) && attempt < retryDelays.length) {
          await Future<void>.delayed(retryDelays[attempt]);
          if (cancel?.isCancelled ?? false) throw const AiException('Cancelled.');
          continue;
        }
        throw _error(e, status, message);
      }
    }
  }

  AppException _error(DioException e, int? status, String message) {
    if (status == null) {
      return NetworkException(
        e.type == DioExceptionType.receiveTimeout
            ? '$provider took too long to answer. Try again.'
            : '$provider is not reachable. Check your connection.',
      );
    }
    if (_noCredit(status, message)) {
      return AiException('Your $provider account has no credit left. Top it up on their website.');
    }
    return switch (status) {
      401 => AuthException('$provider did not accept the API key.'),
      403 => AuthException('This API key is not allowed to do that. $message'.trim()),
      404 => AiException('$provider does not know this model or address. $message'.trim()),
      413 => AiException('The file is too large for $provider.'),
      429 => AiException('$provider is limiting requests right now. Wait a moment and try again.'),
      >= 500 => AiException('$provider is having problems right now. Try again later.'),
      _ => AiException('$provider refused the request${message.isEmpty ? '.' : ': $message'}'),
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
