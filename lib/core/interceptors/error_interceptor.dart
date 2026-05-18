import 'package:dio/dio.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    return handler.next(err.copyWith(message: _getMessage(err.response)));
  }

  String? _getMessage(Response? response) {
    if (response == null || response.data is! Map) return null;
    return response.data['detail'];
  }
}
