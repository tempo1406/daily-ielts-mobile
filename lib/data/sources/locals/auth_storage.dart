import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class AuthStorage {
  String? getAccessToken();

  String? getRefreshToken();

  Future<void> setAccessToken(String accessToken);

  Future<void> setRefreshToken(String refreshToken);

  Future<void> clear();
}

@LazySingleton(as: AuthStorage)
class AuthStorageImpl implements AuthStorage {
  final SharedPreferences _sharedPreferences;

  AuthStorageImpl(this._sharedPreferences);

  @override
  String? getAccessToken() {
    return _sharedPreferences.getString("access_token");
  }

  @override
  String? getRefreshToken() {
    return _sharedPreferences.getString("refresh_token");
  }

  @override
  Future<void> setAccessToken(String accessToken) async {
    await _sharedPreferences.setString("access_token", accessToken);
  }

  @override
  Future<void> setRefreshToken(String refreshToken) async {
    await _sharedPreferences.setString("refresh_token", refreshToken);
  }

  @override
  Future<void> clear() async {
    await _sharedPreferences.clear();
  }
}
