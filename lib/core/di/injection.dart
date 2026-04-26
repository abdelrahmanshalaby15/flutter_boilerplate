import 'package:get_it/get_it.dart';
import 'package:flutter_boilerplate/core/network/dio_client.dart';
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

Future<void> configureDependencies({
  bool useMockApi = AppConfig.useMockApi,
}) async {
  await locator.reset();

  locator
    ..registerLazySingleton(DioClient.new)
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => useMockApi
          ? const AuthMockDataSourceImpl()
          : AuthRemoteDataSourceImpl(locator<DioClient>().dio),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(locator<AuthRemoteDataSource>()),
    )
    ..registerLazySingleton(() => SignInUseCase(locator<AuthRepository>()))
    ..registerFactory(() => AuthBloc(locator<SignInUseCase>()))
    ..registerLazySingleton<HomeRemoteDataSource>(
      () => useMockApi
          ? const HomeMockDataSourceImpl()
          : HomeRemoteDataSourceImpl(locator<DioClient>().dio),
    )
    ..registerLazySingleton<HomeRepository>(
      () => HomeRepositoryImpl(locator<HomeRemoteDataSource>()),
    )
    ..registerLazySingleton(() => GetHomeDataUseCase(locator<HomeRepository>()))
    ..registerFactory(() => HomeBloc(locator<GetHomeDataUseCase>()));
}
