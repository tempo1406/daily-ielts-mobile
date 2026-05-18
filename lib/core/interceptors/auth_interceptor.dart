import 'package:ielts_learning/core/di/injection.dart';
import 'package:ielts_learning/data/sources/locals/auth_storage.dart';
import 'package:ielts_learning/data/sources/remotes/auth_remote.dart';
import 'package:ielts_learning/helpers/constants/error_status_code.dart';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

class AuthInterceptor extends Interceptor {
  static get forceLogoutStatusCodes => [401, 403];

  @override
  Future onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final authStorage = getIt<AuthStorage>();
    final accessToken = authStorage.getAccessToken();
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.data is Map<String, dynamic>) {
      final body = response.data as Map<String, dynamic>;
      if (body.containsKey('statusCode')) {
        response.extra['apiStatusCode'] = body['statusCode'];
      }
      if (body.containsKey('message')) {
        response.extra['apiMessage'] = body['message'];
      }
      if (body.containsKey('data')) {
        response.data = body['data']; // unwrap
      }
    }
    handler.next(response);
  }

  @override
  Future onError(DioException err, ErrorInterceptorHandler handler) async {
    final logger = getIt<Logger>();
    final res = err.response;
    final body =
        res?.data is Map<String, dynamic>
            ? res?.data as Map<String, dynamic>
            : null;

    final apiStatusCode = body?['statusCode'] ?? res?.statusCode;
    final apiMessage = body?['message'] ?? res?.statusMessage;

    // Bad Gateway
    if (apiStatusCode == ErrorStatusCode.badGateway) {
      logger.e("$apiStatusCode - Bad gateway - ${body ?? res?.data}");
      return handler.reject(
        err.copyWith(message: "Hệ thống đang bảo trì, xin thử lại sau"),
      );
    }

    // User deleted
    if (apiStatusCode == ErrorStatusCode.deletedUser) {
      logger.e("$apiStatusCode - User deleted - ${body ?? res?.data}");
      return handler.reject(err.copyWith(message: apiMessage));
    }

    // Token expired
    if (apiStatusCode == ErrorStatusCode.tokenExpired &&
        !(err.requestOptions.path.contains('refresh-token'))) {
      final authStorage = getIt<AuthStorage>();
      final authRemote = getIt<AuthRemote>();
      final dio = getIt<Dio>(instanceName: 'authorized');
      final refreshToken = authStorage.getRefreshToken();

      if (refreshToken != null) {
        try {
          final newAuth = await authRemote.refreshToken(
            refreshToken: refreshToken,
          );
          await authStorage.setAccessToken(newAuth.accessToken);
          await authStorage.setRefreshToken(newAuth.refreshToken);

          err.requestOptions.headers['Authorization'] =
              'Bearer ${newAuth.accessToken}';
          final newResponse = await dio.fetch(err.requestOptions);
          return handler.resolve(newResponse);
        } catch (e) {
          logger.e("Refresh token failed: $e");
          return handler.reject(
            err.copyWith(message: apiMessage ?? "Phiên đăng nhập hết hạn"),
          );
        }
      }
    }

    return handler.reject(
      err.copyWith(message: apiMessage ?? "Đã xảy ra lỗi không xác định"),
    );
  }
}
