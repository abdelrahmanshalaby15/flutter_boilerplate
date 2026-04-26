import 'package:flutter_boilerplate/features/auth/domain/entities/auth_user.dart';

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSuccess extends AuthState {
  const AuthSuccess(this.user);

  final AuthUser user;
}

class AuthFailure extends AuthState {
  const AuthFailure(this.message);

  final String message;
}
