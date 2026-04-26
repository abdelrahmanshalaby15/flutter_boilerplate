import 'package:fpdart/fpdart.dart';
import 'package:flutter_boilerplate/core/error/failure.dart';
import 'package:flutter_boilerplate/features/home/domain/entities/home_data.dart';
import 'package:flutter_boilerplate/features/home/domain/repositories/home_repository.dart';

class GetHomeDataUseCase {
  const GetHomeDataUseCase(this._repository);

  final HomeRepository _repository;

  Future<Either<Failure, HomeData>> call() {
    return _repository.getHomeData();
  }
}
