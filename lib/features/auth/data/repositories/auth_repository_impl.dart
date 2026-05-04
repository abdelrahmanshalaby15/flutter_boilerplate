import 'package:fpdart/fpdart.dart';
import 'package:flutter_boilerplate/core/error/failure.dart';
import 'package:flutter_boilerplate/core/network/safe_api_call.dart';
import 'package:flutter_boilerplate/core/network/token_storage.dart';
import 'package:flutter_boilerplate/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter_boilerplate/features/auth/domain/entities/auth_user.dart';
import 'package:flutter_boilerplate/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource, this._tokenStorage);

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<Either<Failure, AuthUser>> signIn({
    required String email,
    required String password,
  }) {
    return safeApiCall(() async {
      final userModel = await _remoteDataSource.signIn(
        email: email,
        password: password,
      );
      await _tokenStorage.save(
        accessToken: userModel.token,
        refreshToken: userModel.refreshToken,
      );
      return userModel.toEntity();
    });
  }
}
