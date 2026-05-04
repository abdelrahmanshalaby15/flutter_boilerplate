import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_boilerplate/core/error/exceptions.dart';

class ErrorInterceptor extends Interceptor {
  ErrorInterceptor({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.error is ApiException) {
      return handler.next(err);
    }

    final mapped = await _mapDioException(err);
    final next = DioException(
      requestOptions: err.requestOptions,
      response: err.response,
      type: err.type,
      error: mapped,
      message: mapped.message,
    );
    return handler.next(next);
  }

  Future<ApiException> _mapDioException(DioException err) async {
    if (err.type == DioExceptionType.cancel) {
      return CancelledException(err.message ?? 'Request cancelled');
    }

    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      return TimeoutException(err.message ?? 'Request timed out');
    }

    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.badCertificate) {
      return NetworkException(err.message ?? 'Connection error');
    }

    if (err.type == DioExceptionType.unknown) {
      final results = await _connectivity.checkConnectivity();
      final offline =
          results.contains(ConnectivityResult.none) || results.isEmpty;
      if (offline) {
        return const NetworkException('No network connection');
      }
    }

    final status = err.response?.statusCode;
    final data = err.response?.data;
    final message = _messageFromData(data) ?? err.message ?? 'Request failed';

    switch (status) {
      case 401:
        return UnauthorizedException(message, statusCode: status);
      case 403:
        return ForbiddenException(message, statusCode: status);
      case 404:
        return NotFoundException(message, statusCode: status);
      case 422:
        return ValidationException(message, statusCode: status);
      default:
        if (status != null && status >= 500) {
          return ServerException(message, statusCode: status);
        }
        if (status != null && status >= 400) {
          return UnknownApiException(message, statusCode: status);
        }
        return UnknownApiException(message, statusCode: status);
    }
  }

  String? _messageFromData(dynamic data) {
    if (data is Map<String, dynamic>) {
      final msg = data['message'] ?? data['error_description'] ?? data['error'];
      if (msg is String) {
        return msg;
      }
    }
    if (data is String) {
      return data;
    }
    return null;
  }
}
