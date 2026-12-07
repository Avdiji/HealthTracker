import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Pairing secrets (device secret, connector token). Never logged or exported (F-DS-02).
final class SecureStorageService {
  const SecureStorageService(this._s);
  final FlutterSecureStorage _s;

  static const _deviceSecret = 'relay_device_secret';
  static const _connectorToken = 'relay_connector_token';

  Future<String?> deviceSecret() => _s.read(key: _deviceSecret);
  Future<String?> connectorToken() => _s.read(key: _connectorToken);

  Future<void> saveDeviceSecret(String v) => _s.write(key: _deviceSecret, value: v);
  Future<void> saveConnectorToken(String v) => _s.write(key: _connectorToken, value: v);

  Future<void> clear() async {
    await _s.delete(key: _deviceSecret);
    await _s.delete(key: _connectorToken);
  }
}

final secureStorageProvider = Provider<SecureStorageService>(
  (ref) => const SecureStorageService(FlutterSecureStorage()),
);
