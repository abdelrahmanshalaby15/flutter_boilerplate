import 'package:fpdart/fpdart.dart';
import 'package:flutter_boilerplate/core/error/failure.dart';
import 'package:flutter_boilerplate/core/network/safe_api_call.dart';
import 'package:flutter_boilerplate/features/home/data/datasources/home_remote_data_source.dart';
import 'package:flutter_boilerplate/features/home/domain/entities/home_data.dart';
import 'package:flutter_boilerplate/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._remoteDataSource);

  final HomeRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, HomeData>> getHomeData() {
    return safeApiCall(() async {
      final homeData = await _remoteDataSource.getHomeData();
      return homeData.toEntity();
    });
  }
}
