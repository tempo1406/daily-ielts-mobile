import 'dart:async';
import 'dart:io';

import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/sources/locals/user_storage.dart';
import 'package:ielts_learning/data/sources/remotes/user_remote.dart';
import 'package:ielts_learning/models/user_model.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

abstract interface class UserRepository {
  Future<ApiResponse<UserModel>> getCurrentUser();

  Future<ApiResponse<UserModel>> updateUser(UpdateUserRequest request);

  /// Stream user with auto-refresh capability
  Stream<ApiResponse<UserModel>> watchUser({
    Duration refreshInterval = const Duration(minutes: 5),
  });

  Future<ApiResponse<UserModel>> uploadAvatar(File image);

  Future<ApiResponse<bool>> deleteUser(String password);

  /// Manually refresh user stream
  void refreshUser();

  /// Dispose resources
  void dispose();
}

@LazySingleton(as: UserRepository)
class UserRepositoryImpl implements UserRepository {
  final UserRemote _userRemote;
  final UserStorage _userStorage;

  // Subject để control việc refresh manually
  final _refreshController = PublishSubject<void>();

  // Cache latest data
  ApiResponse<UserModel>? _cachedResponse;

  UserRepositoryImpl(this._userRemote, this._userStorage);

  @override
  Future<ApiResponse<UserModel>> getCurrentUser() async {
    try {
      // Try to get from cache first
      final cachedUser = await _userStorage.getUser();
      if (cachedUser != null) {
        _cachedResponse = ApiResponse.success(
          data: cachedUser,
          statusCode: 200,
          message: 'User retrieved from cache',
        );
        return _cachedResponse!;
      }

      // If no cache, fetch from remote
      final user = await _userRemote.getCurrentUser();

      // Save to cache
      await _userStorage.saveUser(user);

      _cachedResponse = ApiResponse.success(
        data: user,
        statusCode: 200,
        message: 'User retrieved successfully',
      );

      return _cachedResponse!;
    } catch (e) {
      _cachedResponse = ApiResponse.failure(
        message: e.toString(),
        statusCode: 500,
      );
      return _cachedResponse!;
    }
  }

  @override
  Future<ApiResponse<UserModel>> updateUser(UpdateUserRequest request) async {
    try {
      final user = await _userRemote.updateUser(request);

      // Update cache
      await _userStorage.saveUser(user);

      _cachedResponse = ApiResponse.success(
        data: user,
        statusCode: 200,
        message: 'User updated successfully',
      );

      // Trigger refresh to update stream listeners
      _refreshController.add(null);

      return _cachedResponse!;
    } catch (e) {
      _cachedResponse = ApiResponse.failure(
        message: e.toString(),
        statusCode: 500,
      );
      return _cachedResponse!;
    }
  }

  @override
  Stream<ApiResponse<UserModel>> watchUser({
    Duration refreshInterval = const Duration(minutes: 5),
  }) {
    // Combine periodic timer với manual refresh
    final periodicStream = Stream.periodic(refreshInterval).startWith(null);

    return Rx.merge([
          // Auto refresh mỗi X phút
          periodicStream,
          // Manual refresh trigger - luôn emit khi refresh để reset isRefreshing state
          _refreshController.stream,
        ])
        .asyncMap((_) => getCurrentUser())
        // Không dùng distinct() vì nó chặn emit khi refresh manual
        // Flutter Bloc đã có built-in optimization để tránh rebuild không cần thiết
        .shareReplay(maxSize: 1); // Share stream và cache latest value
  }

  @override
  Future<ApiResponse<UserModel>> uploadAvatar(File image) async {
    try {
      // Step 1: Upload avatar and get URL
      final avatarUrl = await _userRemote.uploadAvatar(image);

      // Step 2: Update cache
      final cachedUser = await _userStorage.getUser();
      if (cachedUser != null) {
        final updatedUser = cachedUser.copyWith(avatar: avatarUrl);
        await _userStorage.saveUser(updatedUser);
        _cachedResponse = ApiResponse.success(
          data: cachedUser,
          statusCode: 200,
          message: 'Avatar uploaded successfully',
        );
      }

      // Trigger refresh to update stream listeners
      _refreshController.add(null);

      return _cachedResponse!;
    } catch (e) {
      _cachedResponse = ApiResponse.failure(
        message: e.toString(),
        statusCode: 500,
      );
      return _cachedResponse!;
    }
  }

  @override
  Future<ApiResponse<bool>> deleteUser(String password) async {
    try {
      final success = await _userRemote.deleteUser(password);
      return ApiResponse.success(
        data: success,
        statusCode: 200,
        message: 'User deleted successfully',
      );
    } catch (e) {
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  void refreshUser() {
    // Clear cache để force fetch from remote
    _userStorage.clearUser();
    // Clear in-memory cached response
    _cachedResponse = null;
    // Trigger stream refresh
    _refreshController.add(null);
  }

  @override
  void dispose() {
    _refreshController.close();
  }
}
