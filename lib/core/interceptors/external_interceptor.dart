import 'package:dio/dio.dart';

class ExternalInterceptor extends Interceptor {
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
        response.data = body['data'];
      }
    }
    handler.next(response);
  }
}
