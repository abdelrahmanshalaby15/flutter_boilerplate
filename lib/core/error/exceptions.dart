class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class NetworkException extends ApiException {
  const NetworkException(super.message, {super.statusCode});
}

class TimeoutException extends ApiException {
  const TimeoutException(super.message, {super.statusCode});
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException(super.message, {super.statusCode});
}

class ForbiddenException extends ApiException {
  const ForbiddenException(super.message, {super.statusCode});
}

class NotFoundException extends ApiException {
  const NotFoundException(super.message, {super.statusCode});
}

class ValidationException extends ApiException {
  const ValidationException(
    super.message, {
    super.statusCode,
    this.errors = const {},
  });

  final Map<String, List<String>> errors;
}

class ServerException extends ApiException {
  const ServerException(super.message, {super.statusCode});
}

class CancelledException extends ApiException {
  const CancelledException(super.message, {super.statusCode});
}

class UnknownApiException extends ApiException {
  const UnknownApiException(super.message, {super.statusCode});
}
