import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boilerplate/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:flutter_boilerplate/features/auth/presentation/bloc/auth_event.dart';
import 'package:flutter_boilerplate/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._signInUseCase) : super(const AuthInitial()) {
    on<AuthSignInRequested>(_onSignInRequested);
  }

  final SignInUseCase _signInUseCase;

  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await _signInUseCase(
      email: event.email,
      password: event.password,
    );
    result.match(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }
}
