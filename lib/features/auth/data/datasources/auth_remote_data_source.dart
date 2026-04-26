import 'package:dio/dio.dart';
import 'package:flutter_boilerplate/core/error/exceptions.dart';
import 'package:flutter_boilerplate/features/auth/data/models/auth_user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthUserModel> signIn({
    required String email,
    required String password,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AuthUserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response data');
      }

      return AuthUserModel.fromJson(data);
    } on DioException catch (exception) {
      throw ServerException(
        exception.response?.data?.toString() ??
            exception.message ??
            'Network error',
      );
    }
  }
}

class AuthMockDataSourceImpl implements AuthRemoteDataSource {
  const AuthMockDataSourceImpl();

  @override
  Future<AuthUserModel> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return AuthUserModel(id: 'mock-user-1', email: email, token: 'mock-token');
  }
}
