import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:flutter_boilerplate/core/network/auth_event_bus.dart';
import 'package:flutter_boilerplate/core/network/http_clients_module.dart';
import 'package:flutter_boilerplate/core/network/interceptors/auth_interceptor.dart';
import 'package:flutter_boilerplate/core/network/interceptors/error_interceptor.dart';
import 'package:flutter_boilerplate/core/network/token_storage.dart';
import 'package:flutter_boilerplate/core/utils/app_config.dart';
import 'package:flutter_boilerplate/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter_boilerplate/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_boilerplate/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_boilerplate/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:flutter_boilerplate/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_boilerplate/features/home/data/datasources/home_remote_data_source.dart';
import 'package:flutter_boilerplate/features/home/data/repositories/home_repository_impl.dart';
import 'package:flutter_boilerplate/features/home/domain/repositories/home_repository.dart';
import 'package:flutter_boilerplate/features/home/domain/usecases/get_home_data_usecase.dart';
import 'package:flutter_boilerplate/features/home/presentation/bloc/home_bloc.dart';

final GetIt locator = GetIt.instance;

/// Network interceptors: AuthInterceptor, ErrorInterceptor, and PrettyDioLogger
/// are registered here for explicit DI. RefreshTokenInterceptor is constructed
/// inside HttpClientsModule.create because it must hold the same Dio instance
/// used for API calls (retry via dio.fetch).
Future<void> configureDependencies({
  bool useMockApi = AppConfig.useMockApi,
}) async {
  await locator.reset();

  locator
    ..registerLazySingleton<TokenStorage>(SecureTokenStorage.new)
    ..registerLazySingleton(AuthEventBus.new)
    ..registerLazySingleton<AuthInterceptor>(
      () => AuthInterceptor(locator<TokenStorage>()),
    )
    ..registerLazySingleton<ErrorInterceptor>(ErrorInterceptor.new)
    ..registerLazySingleton<PrettyDioLogger>(
      () => PrettyDioLogger(requestHeader: true, requestBody: true),
    )
    ..registerLazySingleton<HttpClientsModule>(
      () => HttpClientsModule.create(
        tokenStorage: locator<TokenStorage>(),
        authEventBus: locator<AuthEventBus>(),
        authInterceptor: locator<AuthInterceptor>(),
        errorInterceptor: locator<ErrorInterceptor>(),
        prettyDioLogger: locator<PrettyDioLogger>(),
      ),
    )
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => useMockApi
          ? const AuthMockDataSourceImpl()
          : AuthRemoteDataSourceImpl(locator<HttpClientsModule>().api),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        locator<AuthRemoteDataSource>(),
        locator<TokenStorage>(),
      ),
    )
    ..registerLazySingleton(() => SignInUseCase(locator<AuthRepository>()))
    ..registerFactory(() => AuthBloc(locator<SignInUseCase>()))
    ..registerLazySingleton<HomeRemoteDataSource>(
      () => useMockApi
          ? const HomeMockDataSourceImpl()
          : HomeRemoteDataSourceImpl(locator<HttpClientsModule>().api),
    )
    ..registerLazySingleton<HomeRepository>(
      () => HomeRepositoryImpl(locator<HomeRemoteDataSource>()),
    )
    ..registerLazySingleton(() => GetHomeDataUseCase(locator<HomeRepository>()))
    ..registerFactory(() => HomeBloc(locator<GetHomeDataUseCase>()));
}
