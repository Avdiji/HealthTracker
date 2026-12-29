import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../utils/exceptions/app_exception.dart';
import 'models/off_product_in.dart';
import 'off_client.dart';

/// Barcode lookup on Open Food Facts. The only network call of the app outside the AI provider (F-FS-01).
final class OffClientService {
  OffClientService([OffClient? client]) : _client = client ?? OffClient();
  final OffClient _client;

  /// Product names come in [language] (a code like "de") when there is a translation.
  Future<OffProductIn?> lookup(String barcode, {required String language}) async {
    try {
      final j = await _client.product(barcode, language: language);
      return j == null ? null : OffProductIn.fromJson(barcode, j, language: language);
    } on DioException {
      throw const NetworkException('Open Food Facts is not reachable right now.', code: ErrorCode.offUnreachable);
    }
  }
}

final offClientServiceProvider = Provider<OffClientService>((ref) => OffClientService());
