import 'package:dio/dio.dart';
import 'package:flutter_boilerplate/core/error/exceptions.dart';
import 'package:flutter_boilerplate/core/error/failure.dart';

Failure mapExceptionToFailure(Object error, StackTrace stackTrace) {
  if (error is DioException && error.error is ApiException) {
    return mapExceptionToFailure(error.error! as ApiException, stackTrace);
  }

  if (error is UnauthorizedException) {
    return UnauthorizedFailure(error.message);
  }
  if (error is ForbiddenException) {
    return ForbiddenFailure(error.message);
  }
  if (error is NotFoundException) {
    return NotFoundFailure(error.message);
  }
  if (error is ValidationException) {
    return ValidationFailure(error.message, errors: error.errors);
  }
  if (error is NetworkException) {
    return NetworkFailure(error.message);
  }
  if (error is TimeoutException) {
    return TimeoutFailure(error.message);
  }
  if (error is ServerException) {
    return ServerFailure(error.message);
  }
  if (error is CancelledException) {
    return CancelledFailure(error.message);
  }
  if (error is UnknownApiException) {
    return UnexpectedFailure(error.message);
  }
  if (error is ApiException) {
    return UnexpectedFailure(error.message);
  }

  if (error is DioException) {
    final inner = error.error;
    if (inner is ApiException) {
      return mapExceptionToFailure(inner, stackTrace);
    }
    return UnexpectedFailure(error.message ?? 'Unexpected network error');
  }

  return UnexpectedFailure(error.toString());
}
