import 'package:equatable/equatable.dart';

/// A sealed class representing the result of an API call
sealed class ApiResult<T> extends Equatable {
  const ApiResult();

  @override
  List<Object?> get props => [];
}

/// Success state with data
final class Success<T> extends ApiResult<T> {
  final T data;

  const Success(this.data);

  @override
  List<Object?> get props => [data];
}

/// Failure state with error details
final class Failure<T> extends ApiResult<T> {
  final String message;
  final int? statusCode;
  final dynamic error;

  const Failure({
    required this.message,
    this.statusCode,
    this.error,
  });

  @override
  List<Object?> get props => [message, statusCode, error];
}

/// Loading state (optional, if you want to use it)
final class Loading<T> extends ApiResult<T> {
  const Loading();
}

/// Extension methods for ApiResult
extension ApiResultExtension<T> on ApiResult<T> {
  /// Returns true if the result is Success
  bool get isSuccess => this is Success<T>;

  /// Returns true if the result is Failure
  bool get isFailure => this is Failure<T>;

  /// Returns true if the result is Loading
  bool get isLoading => this is Loading<T>;

  /// Returns the data if Success, null otherwise
  T? get dataOrNull => switch (this) {
        Success(data: final data) => data,
        _ => null,
      };

  /// Returns the error message if Failure, null otherwise
  String? get errorOrNull => switch (this) {
        Failure(message: final message) => message,
        _ => null,
      };

  /// Executes callbacks based on the result type
  R when<R>({
    required R Function(T data) success,
    required R Function(String message, int? statusCode) failure,
    R Function()? loading,
  }) {
    return switch (this) {
      Success(data: final data) => success(data),
      Failure(message: final message, statusCode: final code) =>
        failure(message, code),
      Loading() => loading?.call() ?? failure('Loading...', null),
    };
  }

  /// Executes callbacks based on the result type (optional variants)
  R maybeWhen<R>({
    R Function(T data)? success,
    R Function(String message, int? statusCode)? failure,
    R Function()? loading,
    required R Function() orElse,
  }) {
    return switch (this) {
      Success(data: final data) => success?.call(data) ?? orElse(),
      Failure(message: final message, statusCode: final code) =>
        failure?.call(message, code) ?? orElse(),
      Loading() => loading?.call() ?? orElse(),
    };
  }
}
