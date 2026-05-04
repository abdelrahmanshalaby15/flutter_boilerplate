import 'package:dio/dio.dart';
import 'package:flutter_boilerplate/core/error/exceptions.dart';
import 'package:flutter_boilerplate/core/network/token_refresher.dart';
import 'package:flutter_boilerplate/core/network/token_storage.dart';
import 'package:flutter_boilerplate/core/utils/app_config.dart';

class KeycloakTokenRefresher implements TokenRefresher {
  KeycloakTokenRefresher({
    required TokenStorage tokenStorage,
    required Dio refreshDio,
  }) : _tokenStorage = tokenStorage,
       _refreshDio = refreshDio;

  final TokenStorage _tokenStorage;
  final Dio _refreshDio;

  @override
  Future<void> refresh() async {
    final endpoint = AppConfig.keycloakTokenEndpoint;
    if (endpoint == null || endpoint.isEmpty) {
      throw const UnauthorizedException(
        'Keycloak is not configured (KEYCLOAK_BASE_URL / KEYCLOAK_REALM)',
      );
    }
    if (AppConfig.keycloakClientId.isEmpty) {
      throw const UnauthorizedException(
        'KEYCLOAK_CLIENT_ID is required for token refresh',
      );
    }

    final refreshToken = await _tokenStorage.readRefresh();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const UnauthorizedException('No refresh token available');
    }

    final body = <String, String>{
      'grant_type': 'refresh_token',
      'refresh_token': refreshToken,
      'client_id': AppConfig.keycloakClientId,
    };
    if (AppConfig.keycloakClientSecret.isNotEmpty) {
      body['client_secret'] = AppConfig.keycloakClientSecret;
    }

    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        endpoint,
        data: body,
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          headers: const {'Accept': 'application/json'},
        ),
      );

      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty token response', statusCode: 502);
      }

      final accessToken = data['access_token'] as String?;
      if (accessToken == null || accessToken.isEmpty) {
        throw const ServerException('Missing access_token in response');
      }

      final newRefresh = data['refresh_token'] as String?;
      await _tokenStorage.save(
        accessToken: accessToken,
        refreshToken: newRefresh ?? refreshToken,
      );
    } on DioException catch (e) {
      final message =
          e.response?.data?.toString() ?? e.message ?? 'Refresh failed';
      throw UnauthorizedException(message, statusCode: e.response?.statusCode);
    }
  }
}
