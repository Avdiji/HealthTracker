import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// API keys of the AI providers. Never logged or exported (F-DS-02).
interface class SecureStorageService {
  const SecureStorageService(this._s);
  final FlutterSecureStorage _s;

  static String _key(String provider) => 'ai_key_$provider';

  Future<String?> apiKey(String provider) => _s.read(key: _key(provider));

  Future<void> saveApiKey(String provider, String? key) async {
    if (key == null) {
      await _s.delete(key: _key(provider));
    } else {
      await _s.write(key: _key(provider), value: key);
    }
    // Secrets of the removed Claude relay (app versions before the API keys).
    await _s.delete(key: 'relay_device_secret');
    await _s.delete(key: 'relay_connector_token');
  }
}

final secureStorageProvider = Provider<SecureStorageService>(
  (ref) => const SecureStorageService(FlutterSecureStorage()),
);
