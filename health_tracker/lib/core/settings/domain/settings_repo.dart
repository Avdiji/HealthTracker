import 'app_settings_entity.dart';
import 'user_profile_entity.dart';

abstract interface class SettingsRepo {
  Stream<UserProfile?> watchProfile();
  Future<UserProfile?> getProfile();
  Future<void> saveProfile(UserProfile profile);

  Stream<AppSettings> watchSettings();
  Future<AppSettings> getSettings();
  Future<void> saveSettings(AppSettings settings);
}
