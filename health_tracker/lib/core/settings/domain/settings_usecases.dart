import 'app_settings_entity.dart';
import 'settings_repo.dart';
import 'user_profile_entity.dart';

final class SaveProfileUseCase {
  const SaveProfileUseCase(this._repo);
  final SettingsRepo _repo;

  Future<void> call(UserProfile profile) => _repo.saveProfile(profile);
}

final class UpdateSettingsUseCase {
  const UpdateSettingsUseCase(this._repo);
  final SettingsRepo _repo;

  Future<void> call(AppSettings Function(AppSettings) update) async =>
      _repo.saveSettings(update(await _repo.getSettings()));
}
