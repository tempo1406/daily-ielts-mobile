import 'dart:convert';

import 'package:ielts_learning/models/user_model.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class UserStorage {
  Future<void> saveUser(UserModel user);
  Future<UserModel?> getUser();
  Future<void> clearUser();
}

@LazySingleton(as: UserStorage)
class UserStorageImpl implements UserStorage {
  final SharedPreferences _sharedPreferences;

  static const String _userKey = 'current_user';
  static const String _userTimestampKey = 'current_user_timestamp';
  static const int _cacheExpirationHours = 100;

  UserStorageImpl(this._sharedPreferences);

  @override
  Future<void> saveUser(UserModel user) async {
    // Lưu dữ liệu user
    await _sharedPreferences.setString(_userKey, jsonEncode(user.toJson()));

    // Lưu timestamp hiện tại
    await _sharedPreferences.setInt(
      _userTimestampKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Future<UserModel?> getUser() async {
    final userJson = _sharedPreferences.getString(_userKey);
    final timestamp = _sharedPreferences.getInt(_userTimestampKey);

    if (userJson == null || timestamp == null) {
      return null;
    }

    // Parse dữ liệu user
    final user = UserModel.fromJson(jsonDecode(userJson));

    // Kiểm tra cache expiration (ví dụ: 1 giờ)
    final savedTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final difference = now.difference(savedTime);

    // Nếu cache quá cũ (> 1 giờ), xóa và return null để fetch lại
    if (difference.inHours > _cacheExpirationHours) {
      await clearUser();
      return null;
    }

    return user;
  }

  @override
  Future<void> clearUser() async {
    await _sharedPreferences.remove(_userKey);
    await _sharedPreferences.remove(_userTimestampKey);
  }
}
