import 'package:dio/dio.dart';
import 'package:flutter_boilerplate/core/network/auth_event_bus.dart';
import 'package:flutter_boilerplate/core/network/token_refresher.dart';
import 'package:flutter_boilerplate/core/network/token_storage.dart';

class RefreshTokenInterceptor extends Interceptor {
  RefreshTokenInterceptor({
    required Dio dio,
    required TokenRefresher tokenRefresher,
    required TokenStorage tokenStorage,
    required AuthEventBus authEventBus,
  }) : _dio = dio,
       _tokenRefresher = tokenRefresher,
       _tokenStorage = tokenStorage,
       _authEventBus = authEventBus;

  final Dio _dio;
  final TokenRefresher _tokenRefresher;
  final TokenStorage _tokenStorage;
  final AuthEventBus _authEventBus;

  Future<void>? _refreshing;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    if (status != 401) {
      return handler.next(err);
    }

    if (err.requestOptions.extra['skip_auth_refresh'] == true) {
      return handler.next(err);
    }

    try {
      await _ensureRefreshed();
      final response = await _dio.fetch<dynamic>(err.requestOptions);
      return handler.resolve(response);
    } catch (e, _) {
      await _tokenStorage.clear();
      _authEventBus
        ..emit(RefreshFailedEvent(e.toString()))
        ..emit(const UnauthorizedEvent());
      return handler.next(err);
    }
  }

  Future<void> _ensureRefreshed() {
    if (_refreshing != null) {
      return _refreshing!;
    }
    _refreshing = _tokenRefresher.refresh().whenComplete(() {
      _refreshing = null;
    });
    return _refreshing!;
  }
}
