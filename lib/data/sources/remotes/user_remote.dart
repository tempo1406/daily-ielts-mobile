import 'dart:io';

import 'package:dio/dio.dart';
import 'package:ielts_learning/models/user_model.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract interface class UserRemote {
  Future<UserModel> getCurrentUser();
  Future<UserModel> updateUser(UpdateUserRequest request);
  Future<String> uploadAvatar(File image);
  Future<bool> deleteUser(String password);
}

@LazySingleton(as: UserRemote)
class UserRemoteImpl implements UserRemote {
  final Dio _dio;
  final Logger _logger;

  UserRemoteImpl(@Named('authorized') this._dio, this._logger);

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      _logger.d('Getting current user');

      final response = await _dio.get('/v1/users/profile');

      _logger.d('Get current user response: ${response.data}');

      if (response.data != null && response.statusCode == 200) {
        // Response data đã được unwrap bởi AuthInterceptor
        return UserModel.fromJson(response.data);
      } else {
        throw Exception(
          'Failed to get current user: ${response.statusMessage}',
        );
      }
    } catch (e) {
      _logger.e('Error getting current user: $e');
      throw Exception('Failed to get current user: $e');
    }
  }

  @override
  Future<UserModel> updateUser(UpdateUserRequest request) async {
    try {
      final data = request.toJsonNonNull();
      _logger.d('Updating user with data: $data');

      final response = await _dio.put('/v1/users/profile', data: data);

      _logger.d('Update user response: ${response.data}');

      if (response.data != null && response.statusCode == 200) {
        return UserModel.fromJson(response.data);
      } else {
        throw Exception('Failed to update user: ${response.statusMessage}');
      }
    } catch (e) {
      _logger.e('Error updating user: $e');
      throw Exception('Failed to update user: $e');
    }
  }

  @override
  Future<String> uploadAvatar(File image) async {
    try {
      final fileName = image.path.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(image.path, filename: fileName),
      });

      _logger.d('Uploading avatar: $fileName');

      final response = await _dio.post(
        '/v1/users/upload-avatar',
        data: formData,
      );

      _logger.d('Upload avatar response: ${response.data}');

      if (response.data != null && response.statusCode == 201) {
        return response.data.toString();
      } else {
        throw Exception('Failed to upload avatar: ${response.statusMessage}');
      }
    } catch (e) {
      _logger.e('Error uploading avatar: $e');
      throw Exception('Failed to upload avatar: $e');
    }
  }

  @override
  Future<bool> deleteUser(String password) async {
    try {
      final response = await _dio.delete(
        '/v1/users/account',
        data: {'password': password},
      );
      if (response.data != null && response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Failed to delete user: ${response.statusMessage}');
      }
    } catch (e) {
      _logger.e('Error deleting user: $e');
      throw Exception('Failed to delete user: $e');
    }
  }
}
