import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_boilerplate/features/home/domain/entities/home_data.dart';

part 'home_data_model.freezed.dart';
part 'home_data_model.g.dart';

@freezed
class HomeDataModel with _$HomeDataModel {
  const factory HomeDataModel({
    required String title,
    required String subtitle,
    required int pendingTasks,
  }) = _HomeDataModel;

  const HomeDataModel._();

  factory HomeDataModel.fromJson(Map<String, dynamic> json) =>
      _$HomeDataModelFromJson(json);

  HomeData toEntity() {
    return HomeData(
      title: title,
      subtitle: subtitle,
      pendingTasks: pendingTasks,
    );
  }
}
