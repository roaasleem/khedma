import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:khedma/core/models/user_model.dart';
import 'package:khedma/features/auth/presentation/cubit/auth_state.dart';
import 'package:khedma/core/network/user_api_service.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  final UserApiService userApiService = UserApiService();
  Future<void> signUp(UserModel user) async {
    try {
      emit(AuthLoading());

      final users = await userApiService.getUsers();

      final emailExists = users.any(
        (existingUser) =>
            existingUser.email.trim().toLowerCase() ==
            user.email.trim().toLowerCase(),
      );

      if (emailExists) {
        emit(AuthError('This email is already registered'));
        return;
      }

      final createdUser = await userApiService.createUser(user.toJson());

      emit(AuthAuthenticated(createdUser));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> logIn(String email, String password) async {
    try {
      emit(AuthLoading());
      final users = await userApiService.getUsers();
      final matchingUsers = users.where((user) => user.email == email).toList();
      if (matchingUsers.isEmpty) {
        emit(AuthError('User not found'));
        return;
      }
      final user = matchingUsers.first;
      if (user.password != password) {
        emit(AuthError('Wrong password'));
        return;
      }
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<bool> toggleFavorite(String workerId) async {
    final currentState = state;
    if (currentState is! AuthAuthenticated) return false;

    final favorites = [...currentState.user.favorites];
    if (favorites.contains(workerId)) {
      favorites.remove(workerId);
    } else {
      favorites.add(workerId);
    }

    try {
      final updatedUser = await userApiService.updateUser(
        currentState.user.id,
        currentState.user.copyWith(favorites: favorites).toJson(),
      );
      emit(AuthAuthenticated(updatedUser));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
    required String phone,
    required String area,
    required String avatar,
  }) async {
    final currentState = state;

    if (currentState is! AuthAuthenticated) return false;

    try {
      final users = await userApiService.getUsers();

      final emailExists = users.any(
        (user) =>
            user.id != currentState.user.id &&
            user.email.trim().toLowerCase() == email.trim().toLowerCase(),
      );

      if (emailExists) return false;

      final updatedUser = currentState.user.copyWith(
        name: name,
        email: email,
        phone: phone,
        area: area,
        avatar: avatar,
      );

      final result = await userApiService.updateUser(
        updatedUser.id,
        updatedUser.toJson(),
      );

      emit(AuthAuthenticated(result));
      return true;
    } catch (_) {
      return false;
    }
  }

  void logOut() {
    emit(AuthInitial());
  }
}
