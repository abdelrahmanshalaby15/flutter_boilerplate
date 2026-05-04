// Networking stack: API Dio + bare refresh Dio + Keycloak refresher.
//
// ## Interceptor registration vs runtime `onError` order (Dio)
//
// Interceptors are registered in this **list order** on the API client:
//   1. AuthInterceptor
//   2. ErrorInterceptor
//   3. RefreshTokenInterceptor
//   4. PrettyDioLogger
//
// For **requests**, Dio runs `onRequest` in **registration order** (1 then 4).
//
// For **errors**, Dio runs `onError` in **reverse registration order** (4 down to 1),
// i.e. PrettyDioLogger first, then Refresh, then Error, then Auth.
//
// That is why **ErrorInterceptor is registered before RefreshTokenInterceptor**:
// on a 401, **Refresh** runs **before** **Error** maps the failure, so we can
// refresh the session and retry before the error is normalized for callers.
//
// A spec that lists Auth, then Refresh, then Error, then Logger as *registration*
// order would put Error before Refresh on `onError` and break the refresh flow.
//
// Canonical **registration** order used here:
// Auth, Error, Refresh, PrettyDioLogger.

import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:flutter_boilerplate/core/network/auth_event_bus.dart';
import 'package:flutter_boilerplate/core/network/interceptors/auth_interceptor.dart';
import 'package:flutter_boilerplate/core/network/interceptors/error_interceptor.dart';
import 'package:flutter_boilerplate/core/network/interceptors/refresh_token_interceptor.dart';
import 'package:flutter_boilerplate/core/network/keycloak_token_refresher.dart';
import 'package:flutter_boilerplate/core/network/token_refresher.dart';
import 'package:flutter_boilerplate/core/network/token_storage.dart';

/// Bundles the main API [Dio], the bare [refreshBare] client used only for
/// Keycloak token refresh (no app interceptors), and the shared [tokenRefresher].
class HttpClientsModule {
  HttpClientsModule({
    required this.api,
    required this.refreshBare,
    required TokenRefresher tokenRefresher,
  }) : _tokenRefresher = tokenRefresher;

  /// Wires [api] and [refreshBare] with interceptors resolved from the container.
  factory HttpClientsModule.create({
    required TokenStorage tokenStorage,
    required AuthEventBus authEventBus,
    required AuthInterceptor authInterceptor,
    required ErrorInterceptor errorInterceptor,
    required PrettyDioLogger prettyDioLogger,
  }) {
    final refreshBare = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        validateStatus: (status) =>
            status != null && status >= 200 && status < 300,
      ),
    );

    final tokenRefresher = KeycloakTokenRefresher(
      tokenStorage: tokenStorage,
      refreshDio: refreshBare,
    );

    final api = Dio(
      BaseOptions(
        baseUrl: 'https://example.com/api',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: const {'Content-Type': 'application/json'},
        validateStatus: (status) =>
            status != null && status >= 200 && status < 300,
      ),
    );

    // Not registered in GetIt: must capture this same [api] instance for retries.
    final refreshTokenInterceptor = RefreshTokenInterceptor(
      dio: api,
      tokenRefresher: tokenRefresher,
      tokenStorage: tokenStorage,
      authEventBus: authEventBus,
    );

    api.interceptors.addAll([
      authInterceptor,
      errorInterceptor,
      refreshTokenInterceptor,
      prettyDioLogger,
    ]);

    return HttpClientsModule(
      api: api,
      refreshBare: refreshBare,
      tokenRefresher: tokenRefresher,
    );
  }

  /// Application API client (base URL, interceptors, validateStatus 2xx).
  final Dio api;

  /// Isolated client for OAuth/Keycloak token endpoint (no interceptors).
  final Dio refreshBare;

  final TokenRefresher _tokenRefresher;

  TokenRefresher get tokenRefresher => _tokenRefresher;
}
