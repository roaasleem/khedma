import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:khedma/core/models/user_model.dart';
import 'package:khedma/core/models/worker_model.dart';
import 'package:khedma/core/enums/user_role.dart';
import 'package:khedma/core/network/user_api_service.dart';
import 'package:khedma/core/network/worker_api_service.dart';
import 'package:khedma/features/auth/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  final UserApiService userApiService = UserApiService();
  final WorkerApiService workerApiService = WorkerApiService();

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
    } catch (e, stackTrace) {
      print('SIGN UP ERROR: $e');
      print(stackTrace);

      emit(AuthError(e.toString()));
    }
  }

  Future<void> logIn(String email, String password) async {
    try {
      print('LOGIN: Started');
      emit(AuthLoading());

      print('LOGIN: Fetching users...');
      final users = await userApiService.getUsers();
      print('LOGIN: Users fetched: ${users.length}');

      final matchingUsers = users
          .where(
            (user) =>
                user.email.trim().toLowerCase() == email.trim().toLowerCase(),
          )
          .toList();

      if (matchingUsers.isEmpty) {
        print('LOGIN: User not found');
        emit(AuthError('User not found'));
        return;
      }

      final user = matchingUsers.first;
      print('LOGIN: User found, role: ${user.role}');

      if (user.password != password) {
        print('LOGIN: Wrong password');
        emit(AuthError('Wrong password'));
        return;
      }

      if (user.role == UserRole.worker) {
        print('LOGIN: Fetching workers...');

        final workers = await workerApiService.getWorkers();

        print('LOGIN: Workers fetched: ${workers.length}');

        WorkerModel? workerProfile;

        for (final worker in workers) {
          if (worker.userId == user.id) {
            workerProfile = worker;
            break;
          }
        }

        if (workerProfile == null) {
          print('LOGIN: No worker profile found');
          emit(AuthAuthenticated(user, needsWorkerRegistration: true));
          return;
        }

        print('LOGIN: Worker profile found');
        emit(AuthAuthenticated(user, worker: workerProfile));
        return;
      }

      print('LOGIN: Authentication successful');
      emit(AuthAuthenticated(user));
    } catch (e, stackTrace) {
      print('LOGIN ERROR: $e');
      print(stackTrace);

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
