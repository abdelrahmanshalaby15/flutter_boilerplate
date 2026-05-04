import 'dart:async';

sealed class AuthEvent {
  const AuthEvent();
}

class UnauthorizedEvent extends AuthEvent {
  const UnauthorizedEvent();
}

class RefreshFailedEvent extends AuthEvent {
  const RefreshFailedEvent(this.message);

  final String message;
}

class AuthEventBus {
  AuthEventBus() : _controller = StreamController<AuthEvent>.broadcast();

  final StreamController<AuthEvent> _controller;

  Stream<AuthEvent> get stream => _controller.stream;

  void emit(AuthEvent event) {
    if (!_controller.isClosed) {
      _controller.add(event);
    }
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}
