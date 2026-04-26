import 'package:dio/dio.dart';
import 'package:flutter_boilerplate/core/error/exceptions.dart';
import 'package:flutter_boilerplate/features/home/data/models/home_data_model.dart';

abstract class HomeRemoteDataSource {
  Future<HomeDataModel> getHomeData();
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  const HomeRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<HomeDataModel> getHomeData() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/home');
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response data');
      }
      return HomeDataModel.fromJson(data);
    } on DioException catch (exception) {
      throw ServerException(
        exception.response?.data?.toString() ??
            exception.message ??
            'Network error',
      );
    }
  }
}

class HomeMockDataSourceImpl implements HomeRemoteDataSource {
  const HomeMockDataSourceImpl();

  @override
  Future<HomeDataModel> getHomeData() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return const HomeDataModel(
      title: 'Home Dashboard',
      subtitle: 'Mock data source is active',
      pendingTasks: 3,
    );
  }
}
