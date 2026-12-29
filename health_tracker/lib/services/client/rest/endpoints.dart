import '../../../config/constants.dart';

abstract final class Endpoints {
  static String offProduct(String barcode, String language) =>
      '${AppConstants.offBaseUrl}/api/v2/product/$barcode.json'
      '?fields=product_name,product_name_en,product_name_$language,brands,nutriments,serving_size,serving_quantity,code';
}
