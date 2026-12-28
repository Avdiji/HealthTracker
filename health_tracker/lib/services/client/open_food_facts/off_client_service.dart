import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../utils/exceptions/app_exception.dart';
import 'models/off_product_in.dart';
import 'off_client.dart';

/// Barcode lookup on Open Food Facts. The only network call of the app outside the AI provider (F-FS-01).
final class OffClientService {
  OffClientService([OffClient? client]) : _client = client ?? OffClient();
  final OffClient _client;

  Future<OffProductIn?> lookup(String barcode) async {
    try {
      final j = await _client.product(barcode);
      return j == null ? null : OffProductIn.fromJson(barcode, j);
    } on DioException {
      throw const NetworkException('Open Food Facts is not reachable right now.');
    }
  }
}

final offClientServiceProvider = Provider<OffClientService>((ref) => OffClientService());
