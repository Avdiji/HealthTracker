import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/assistant/domain/assistant_repo.dart';
import '../../utils/exceptions/app_exception.dart';

/// HTTP side of the relay: `/health` and `/pair` (F-AI-06).
final class RelayPairingService implements RelayClient {
  RelayPairingService([Dio? dio])
    : _dio =
          dio ??
          Dio(BaseOptions(connectTimeout: const Duration(seconds: 8), receiveTimeout: const Duration(seconds: 8)));
  final Dio _dio;

  @override
  Future<Duration> ping(String relayUrl) async {
    final sw = Stopwatch()..start();
    try {
      final r = await _dio.get<Map<String, dynamic>>('$relayUrl/health');
      if (r.data?['service'] != 'healthtracker-relay') {
        throw const NetworkException('This URL answers, but it is not a HealthTracker relay.');
      }
      return sw.elapsed;
    } on DioException catch (e) {
      throw NetworkException('Relay not reachable (${e.response?.statusCode ?? e.type.name}). Check the URL.');
    }
  }

  @override
  Future<(String, String)> pair(String relayUrl, {String? pairKey}) async {
    try {
      final r = await _dio.post<Map<String, dynamic>>(
        '$relayUrl/pair',
        data: {'client': 'healthtracker-android'},
        options: Options(headers: {if (pairKey != null && pairKey.isNotEmpty) 'X-Pair-Key': pairKey}),
      );
      final id = r.data?['device_id'] as String?;
      final secret = r.data?['device_secret'] as String?;
      if (id == null || secret == null) throw const NetworkException('Unexpected answer from the relay.');
      return (id, secret);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) throw const AuthException('The relay needs a pairing key (PAIR_KEY).');
      throw NetworkException('Pairing failed (${e.response?.statusCode ?? e.type.name}).');
    }
  }
}

final relayClientProvider = Provider<RelayClient>((ref) => RelayPairingService());
