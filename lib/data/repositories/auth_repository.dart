import 'package:ielts_learning/core/base/api_response.dart';
import 'package:ielts_learning/data/sources/locals/auth_storage.dart';
import 'package:ielts_learning/data/sources/remotes/auth_remote.dart';
import 'package:ielts_learning/models/auth_model.dart';
import 'package:injectable/injectable.dart';

abstract interface class AuthRepository {
  Future<ApiResponse<Auth>> login({
    required String email,
    required String password,
  });

  Future<ApiResponse<Auth>> loginWithGoogle({required String? idToken});

  Future<ApiResponse<void>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });
}

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemote _authRemote;
  final AuthStorage _authStorage;

  AuthRepositoryImpl(this._authRemote, this._authStorage);

  @override
  Future<ApiResponse<Auth>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _authRemote.login(
        email: email,
        password: password,
      );

      if (response.accessToken.isNotEmpty && response.refreshToken.isNotEmpty) {
        //  set to local storage
        await _authStorage.setAccessToken(response.accessToken);
        await _authStorage.setRefreshToken(response.refreshToken);
      }
      return ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Login successful',
      );
    } catch (e) {
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Future<ApiResponse<Auth>> loginWithGoogle({required String? idToken}) async {
    try {
      final response = await _authRemote.loginWithGoogle(idToken: idToken);

      if (response.accessToken.isNotEmpty && response.refreshToken.isNotEmpty) {
        //  set to local storage
        await _authStorage.setAccessToken(response.accessToken);
        await _authStorage.setRefreshToken(response.refreshToken);
      }
      return ApiResponse.success(
        data: response,
        statusCode: 200,
        message: 'Google login successful',
      );
    } catch (e) {
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }

  @override
  Future<ApiResponse<void>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      await _authRemote.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      );

      return ApiResponse.success(
        data: null,
        statusCode: 200,
        message: 'Register successful',
      );
    } catch (e) {
      return ApiResponse.failure(message: e.toString(), statusCode: 500);
    }
  }
}
