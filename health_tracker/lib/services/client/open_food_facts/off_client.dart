import 'package:dio/dio.dart';

import '../../../config/constants.dart';
import '../rest/endpoints.dart';

/// Raw HTTP access to Open Food Facts.
final class OffClient {
  OffClient([Dio? dio])
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 10),
              headers: {'User-Agent': AppConstants.offUserAgent},
            ),
          );
  final Dio _dio;

  Future<Map<String, dynamic>?> product(String barcode, {required String language}) async {
    try {
      final r = await _dio.get<Map<String, dynamic>>(Endpoints.offProduct(barcode, language));
      return r.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }
}
