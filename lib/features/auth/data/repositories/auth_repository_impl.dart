import 'package:fpdart/fpdart.dart';
import 'package:flutter_boilerplate/core/error/exceptions.dart';
import 'package:flutter_boilerplate/core/error/failure.dart';
import 'package:flutter_boilerplate/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter_boilerplate/features/auth/domain/entities/auth_user.dart';
import 'package:flutter_boilerplate/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, AuthUser>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final userModel = await _remoteDataSource.signIn(
        email: email,
        password: password,
      );
      return right(userModel.toEntity());
    } on ServerException catch (exception) {
      return left(ServerFailure(exception.message));
    } catch (_) {
      return left(const UnexpectedFailure('Unexpected error during sign in'));
    }
  }
}
