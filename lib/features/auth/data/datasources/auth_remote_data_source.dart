import 'package:dio/dio.dart';
import 'package:flutter_boilerplate/core/error/exceptions.dart';
import 'package:flutter_boilerplate/core/network/jwt_payload.dart';
import 'package:flutter_boilerplate/core/utils/app_config.dart';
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

  bool get _useKeycloak {
    final url = AppConfig.keycloakTokenEndpoint;
    return url != null &&
        url.isNotEmpty &&
        AppConfig.keycloakClientId.trim().isNotEmpty;
  }

  @override
  Future<AuthUserModel> signIn({
    required String email,
    required String password,
  }) async {
    if (_useKeycloak) {
      return _signInKeycloak(email: email, password: password);
    }

    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password},
      options: Options(extra: const {'skip_auth_refresh': true}),
    );

    final data = response.data;
    if (data == null) {
      throw const ServerException('Empty response data');
    }

    return AuthUserModel.fromJson(data);
  }

  Future<AuthUserModel> _signInKeycloak({
    required String email,
    required String password,
  }) async {
    final tokenUrl = AppConfig.keycloakTokenEndpoint!;
    final body = <String, String>{
      'grant_type': 'password',
      'client_id': AppConfig.keycloakClientId,
      'username': email,
      'password': password,
    };
    if (AppConfig.keycloakClientSecret.isNotEmpty) {
      body['client_secret'] = AppConfig.keycloakClientSecret;
    }

    final response = await _dio.post<Map<String, dynamic>>(
      tokenUrl,
      data: body,
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: const {'Accept': 'application/json'},
        extra: const {'skip_auth_header': true, 'skip_auth_refresh': true},
      ),
    );

    final data = response.data;
    if (data == null) {
      throw const ServerException('Empty response data');
    }

    final accessToken = data['access_token'] as String?;
    if (accessToken == null || accessToken.isEmpty) {
      throw const ServerException('Missing access_token in response');
    }

    final refreshToken = data['refresh_token'] as String?;
    final claims = decodeJwtPayload(accessToken);
    final id = claims?['sub'] as String? ?? email;
    final resolvedEmail =
        claims?['email'] as String? ??
        claims?['preferred_username'] as String? ??
        email;

    return AuthUserModel(
      id: id,
      email: resolvedEmail,
      token: accessToken,
      refreshToken: refreshToken,
    );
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
    return AuthUserModel(
      id: 'mock-user-1',
      email: email,
      token: 'mock-token',
      refreshToken: 'mock-refresh-token',
    );
  }
}
