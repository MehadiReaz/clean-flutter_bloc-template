import 'dart:io';

import 'package:dio/dio.dart';

import 'api_result.dart';

class NetworkExceptionHandler {
  static ApiResult<T> handleException<T>(dynamic error) {
    if (error is DioException) {
      return _handleDioException(error);
    } else if (error is SocketException) {
      return const Failure(
        message: 'No internet connection',
        statusCode: 0,
      );
    } else if (error is FormatException) {
      return const Failure(
        message: 'Invalid data format',
        statusCode: 0,
      );
    } else {
      return Failure(
        message: error.toString(),
        statusCode: 0,
        error: error,
      );
    }
  }

  static ApiResult<T> _handleDioException<T>(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const Failure(
          message: 'Connection timeout. Please try again.',
          statusCode: 408,
        );

      case DioExceptionType.badResponse:
        return _handleBadResponse(error);

      case DioExceptionType.cancel:
        return const Failure(
          message: 'Request cancelled',
          statusCode: 0,
        );

      case DioExceptionType.connectionError:
        return const Failure(
          message: 'No internet connection',
          statusCode: 0,
        );

      case DioExceptionType.badCertificate:
        return const Failure(
          message: 'Certificate verification failed',
          statusCode: 0,
        );

      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return const Failure(
            message: 'No internet connection',
            statusCode: 0,
          );
        }
        return Failure(
          message: 'Unexpected error occurred',
          statusCode: 0,
          error: error,
        );
    }
  }

  static ApiResult<T> _handleBadResponse<T>(DioException error) {
    final statusCode = error.response?.statusCode;
    final message = _extractErrorMessage(error.response);

    switch (statusCode) {
      case 400:
        return Failure(
          message: message ?? 'Bad request',
          statusCode: statusCode,
          error: error,
        );
      case 401:
        return Failure(
          message: message ?? 'Unauthorized. Please login again.',
          statusCode: statusCode,
          error: error,
        );
      case 403:
        return Failure(
          message: message ?? 'Forbidden. You don\'t have permission.',
          statusCode: statusCode,
          error: error,
        );
      case 404:
        return Failure(
          message: message ?? 'Resource not found',
          statusCode: statusCode,
          error: error,
        );
      case 500:
        return Failure(
          message: message ?? 'Internal server error',
          statusCode: statusCode,
          error: error,
        );
      case 503:
        return Failure(
          message: message ?? 'Service unavailable',
          statusCode: statusCode,
          error: error,
        );
      default:
        return Failure(
          message: message ?? 'Something went wrong',
          statusCode: statusCode,
          error: error,
        );
    }
  }

  static String? _extractErrorMessage(Response? response) {
    try {
      final data = response?.data;
      if (data is Map<String, dynamic>) {
        // Try common error message keys
        return data['message'] ??
            data['error'] ??
            data['msg'] ??
            data['detail'];
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
