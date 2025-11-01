import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

import '../../features/products/data/datasources/remote/product_remote_datasource.dart';
import '../constants/api_constants.dart';

@module
abstract class NetworkModule {
  @lazySingleton
  Dio dio(Logger logger) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          logger.i('REQUEST[${options.method}] => PATH: ${options.uri}');
          logger.i('Headers: ${options.headers}');
          logger.i('Body: ${options.data}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          logger.i(
            'RESPONSE[${response.statusCode}] => DATA: ${response.data}',
          );
          return handler.next(response);
        },
        onError: (e, handler) {
          logger.e('ERROR[${e.response?.statusCode}] => ${e.message}');
          return handler.next(e);
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token if available
          // final token = await getAuthToken();
          // if (token != null) {
          //   options.headers['Authorization'] = 'Bearer $token';
          // }
          return handler.next(options);
        },
        onError: (error, handler) async {
          // Handle token refresh or other error handling
          return handler.next(error);
        },
      ),
    );

    return dio;
  }

  @lazySingleton
  ProductRemoteDataSource productRemoteDataSource(Dio dio) {
    return ProductRemoteDataSource(dio);
  }

  @lazySingleton
  Logger logger() => Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 75,
      colors: true,
      // printEmojis: true,
      // dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );
}
