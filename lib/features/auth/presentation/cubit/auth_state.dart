import 'package:khedma/core/models/user_model.dart';
import 'package:khedma/core/models/worker_model.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthError extends AuthState {
  final String message;

  AuthError(this.message);
}

class AuthAuthenticated extends AuthState {
  final UserModel user;

  final WorkerModel? worker;

  final bool needsWorkerRegistration;

  AuthAuthenticated(
    this.user, {
    this.worker,
    this.needsWorkerRegistration = false,
  });
}
