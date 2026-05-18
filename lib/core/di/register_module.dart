import 'package:ielts_learning/core/interceptors/auth_interceptor.dart';
import 'package:ielts_learning/core/interceptors/external_interceptor.dart';
import 'package:logger/logger.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:ielts_learning/core/configs/env_config.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

@module
abstract class RegisterModule {
  @singleton
  Logger get logger => Logger();

  // create dio instance for authorized requests
  @Named("authorized")
  @singleton
  Dio get dio => Dio(
      // base options
      // response type is json
      // base url is the base url from the env config
      BaseOptions(baseUrl: EnvConfig.baseUrl, responseType: ResponseType.json),
    )
    ..interceptors.addAll([
      AuthInterceptor(),
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
      ),
    ]);

  @Named("external")
  @singleton
  Dio get externalDio => Dio(
      // base options
      // response type is json
      // base url is the base url from the env config
      BaseOptions(baseUrl: EnvConfig.baseUrl, responseType: ResponseType.json),
    )
    ..interceptors.addAll([
      ExternalInterceptor(),
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
      ),
    ]);

  @Named('ielts_external')
  @singleton
  Dio get ieltsExternalDio => Dio(
    BaseOptions(baseUrl: EnvConfig.ieltsUrl, responseType: ResponseType.json),
  )..interceptors.add(PrettyDioLogger(requestBody: true, responseBody: true));

  @preResolve
  @singleton
  Future<SharedPreferences> get sharedPreferences =>
      SharedPreferences.getInstance();
}
