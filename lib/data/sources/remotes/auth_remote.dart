import 'package:ielts_learning/models/auth_model.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

abstract interface class AuthRemote {
  Future<Auth> login({required String email, required String password});
  Future<Auth> refreshToken({required String refreshToken});
  Future<Auth> loginWithGoogle({required String? idToken});
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });
}

@LazySingleton(as: AuthRemote)
class AuthRemoteImpl implements AuthRemote {
  final Dio _dio;
  final Dio _externalDio;

  AuthRemoteImpl(
    @Named('authorized') this._dio,
    @Named('external') this._externalDio,
  );

  @override
  Future<Auth> login({required String email, required String password}) async {
    try {
      final response = await _externalDio.post(
        '/v1/auth/login',
        data: {'email': email, 'password': password},
      );

      final apiStatusCode = response.extra['apiStatusCode'] as int?;
      final apiMessage = response.extra['apiMessage'] as String?;

      if (apiStatusCode == 200 && response.data != null) {
        return Auth(
          accessToken: response.data['accessToken'],
          refreshToken: response.data['refreshToken'],
        );
      } else {
        throw Exception('Login failed: $apiMessage');
      }
    } catch (e) {
      throw Exception('Login exception: $e');
    }
  }

  @override
  Future<Auth> refreshToken({required String refreshToken}) async {
    try {
      final response = await _dio.post(
        '/v1/auth/refresh-token',
        data: {'refreshToken': refreshToken},
      );
      if (response.statusCode == 200 && response.data != null) {
        return Auth(
          accessToken: response.data['accessToken'],
          refreshToken: response.data['refreshToken'],
        );
      } else {
        throw Exception('Refresh token failed: ${response.statusMessage}');
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  @override
  Future<Auth> loginWithGoogle({required String? idToken}) async {
    try {
      print('idToken: $idToken');
      final response = await _externalDio.post(
        '/v1/auth/google-mobile',
        data: {'idToken': idToken},
      );

      final apiStatusCode = response.extra['apiStatusCode'] as int?;
      final apiMessage = response.extra['apiMessage'] as String?;

      if (apiStatusCode == 200 && response.data != null) {
        return Auth(
          accessToken: response.data['accessToken'],
          refreshToken: response.data['refreshToken'],
        );
      } else {
        throw Exception('Google login failed: $apiMessage');
      }
    } catch (e) {
      throw Exception('Google login exception: $e');
    }
  }

  @override
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _externalDio.post(
        '/v1/auth/register',
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 201) {
        return;
      } else {
        throw Exception('Register failed: ${response.statusMessage}');
      }
    } catch (e) {
      throw Exception('Register exception: $e');
    }
  }
}
