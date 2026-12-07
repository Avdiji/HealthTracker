import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/kv_store.dart';
import '../domain/app_settings_entity.dart';
import '../domain/settings_repo.dart';
import '../domain/user_profile_entity.dart';

final class SettingsRepoImpl implements SettingsRepo {
  const SettingsRepoImpl(this._kv);
  final KvStore _kv;

  @override
  Stream<UserProfile?> watchProfile() =>
      _kv.watch(KvKeys.profile).map((j) => j == null ? null : UserProfile.fromJson(j));

  @override
  Future<UserProfile?> getProfile() async {
    final j = await _kv.read(KvKeys.profile);
    return j == null ? null : UserProfile.fromJson(j);
  }

  @override
  Future<void> saveProfile(UserProfile profile) => _kv.write(KvKeys.profile, profile.toJson());

  @override
  Stream<AppSettings> watchSettings() =>
      _kv.watch(KvKeys.settings).map((j) => j == null ? const AppSettings() : AppSettings.fromJson(j));

  @override
  Future<AppSettings> getSettings() async {
    final j = await _kv.read(KvKeys.settings);
    return j == null ? const AppSettings() : AppSettings.fromJson(j);
  }

  @override
  Future<void> saveSettings(AppSettings settings) => _kv.write(KvKeys.settings, settings.toJson());
}

final settingsRepoProvider = Provider<SettingsRepo>((ref) => SettingsRepoImpl(ref.watch(kvStoreProvider)));
