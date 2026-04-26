import 'package:flutter_boilerplate/features/home/domain/entities/home_data.dart';

sealed class HomeState {
  const HomeState();
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  const HomeLoaded(this.data);

  final HomeData data;
}

class HomeFailure extends HomeState {
  const HomeFailure(this.message);

  final String message;
}
