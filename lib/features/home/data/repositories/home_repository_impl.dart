import 'package:fpdart/fpdart.dart';
import 'package:flutter_boilerplate/core/error/exceptions.dart';
import 'package:flutter_boilerplate/core/error/failure.dart';
import 'package:flutter_boilerplate/features/home/data/datasources/home_remote_data_source.dart';
import 'package:flutter_boilerplate/features/home/domain/entities/home_data.dart';
import 'package:flutter_boilerplate/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._remoteDataSource);

  final HomeRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, HomeData>> getHomeData() async {
    try {
      final homeData = await _remoteDataSource.getHomeData();
      return right(homeData.toEntity());
    } on ServerException catch (exception) {
      return left(ServerFailure(exception.message));
    } catch (_) {
      return left(
        const UnexpectedFailure('Unexpected error while loading home'),
      );
    }
  }
}
