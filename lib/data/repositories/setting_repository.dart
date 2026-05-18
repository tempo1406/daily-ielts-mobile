import 'package:ielts_learning/data/sources/locals/setting_storage.dart';
import 'package:ielts_learning/models/setting_model.dart';
import 'package:injectable/injectable.dart';

abstract interface class SettingRepository {
  Future<void> saveSettingPracticeListening(SettingPracticeListening setting);
  SettingPracticeListening getSettingPracticeListening();
  Future<void> clearSettingPracticeListening();
  
  // Translation language preferences
  Future<void> savePreferredTranslationLanguage(String? language);
  String? getPreferredTranslationLanguage();
}

@LazySingleton(as: SettingRepository)
class SettingRepositoryImpl implements SettingRepository {
  final SettingStorage _settingStorage;

  SettingRepositoryImpl(this._settingStorage);

  @override
  Future<void> saveSettingPracticeListening(
    SettingPracticeListening setting,
  ) async {
    await _settingStorage.saveSettingPracticeListening(setting);
  }

  @override
  SettingPracticeListening getSettingPracticeListening() {
    return _settingStorage.getSettingPracticeListening() ??
        const SettingPracticeListening(
          autoReplayCount: 1,
          timeBetweenRepeat: 3,
          textSize: 16.0,
          showNextWordHint: true,
        );
  }

  @override
  Future<void> clearSettingPracticeListening() async {
    await _settingStorage.clearSettingPracticeListening();
  }

  @override
  Future<void> savePreferredTranslationLanguage(String? language) async {
    final currentSetting = getSettingPracticeListening();
    final updatedSetting = currentSetting.copyWith(preferredTranslationLanguage: language);
    await saveSettingPracticeListening(updatedSetting);
  }

  @override
  String? getPreferredTranslationLanguage() {
    return getSettingPracticeListening().preferredTranslationLanguage;
  }
}
