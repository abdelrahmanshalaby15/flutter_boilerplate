import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boilerplate/features/home/domain/usecases/get_home_data_usecase.dart';
import 'package:flutter_boilerplate/features/home/presentation/bloc/home_event.dart';
import 'package:flutter_boilerplate/features/home/presentation/bloc/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._getHomeDataUseCase) : super(const HomeInitial()) {
    on<HomeRequested>(_onRequested);
  }

  final GetHomeDataUseCase _getHomeDataUseCase;

  Future<void> _onRequested(
    HomeRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(const HomeLoading());
    final result = await _getHomeDataUseCase();
    result.match(
      (failure) => emit(HomeFailure(failure.message)),
      (data) => emit(HomeLoaded(data)),
    );
  }
}
