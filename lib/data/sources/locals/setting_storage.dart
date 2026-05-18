import 'dart:convert';

import 'package:ielts_learning/models/setting_model.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class SettingStorage {
  Future<void> saveSettingPracticeListening(SettingPracticeListening setting);
  SettingPracticeListening? getSettingPracticeListening();
  Future<void> clearSettingPracticeListening();
}

@LazySingleton(as: SettingStorage)
class SettingStorageImpl implements SettingStorage {
  final SharedPreferences _sharedPreferences;

  SettingStorageImpl(this._sharedPreferences);

  @override
  Future<void> saveSettingPracticeListening(
    SettingPracticeListening setting,
  ) async {
    await _sharedPreferences.setString(
      'setting_practice_listening',
      jsonEncode(setting),
    );
  }

  @override
  SettingPracticeListening? getSettingPracticeListening() {
    final setting = _sharedPreferences.getString('setting_practice_listening');
    return setting != null
        ? SettingPracticeListening.fromJson(jsonDecode(setting))
        : null;
  }

  @override
  Future<void> clearSettingPracticeListening() async {
    await _sharedPreferences.remove('setting_practice_listening');
  }
}
