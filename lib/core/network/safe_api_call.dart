import 'package:fpdart/fpdart.dart';
import 'package:flutter_boilerplate/core/error/exceptions.dart';
import 'package:flutter_boilerplate/core/error/failure.dart';
import 'package:flutter_boilerplate/core/network/api_exception_mapper.dart';

Future<Either<Failure, T>> safeApiCall<T>(Future<T> Function() run) async {
  try {
    return right(await run());
  } on ApiException catch (e, st) {
    return left(mapExceptionToFailure(e, st));
  } catch (e, st) {
    return left(mapExceptionToFailure(e, st));
  }
}
