import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'core/routes/app_routes.dart';

import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/auth_state.dart';
import 'features/auth/presentation/screens/login_screen.dart';

import 'features/splash/presentation/screens/splash_screen.dart';

import 'features/home/presentation/cubit/home_cubit.dart';
import 'features/home/presentation/screens/home_screen.dart';

import 'features/favorites/presentation/cubit/favorites_cubit.dart';
import 'features/favorites/presentation/screens/favorites_screen.dart';

import 'features/worker_dashboard/presentation/screens/worker_dashboard_screen.dart';
import 'features/worker_dashboard/presentation/cubit/worker_dashboard_cubit.dart';

import 'features/search/presentation/screens/search_screen.dart';
import 'features/customer_profile/presentation/screens/customer_profile_screen.dart';
import 'features/admin_dashboard/presentation/screens/admin_dashboard_screen.dart';

import 'features/worker_registration/presentation/screens/worker_registration_screen.dart';

class KhedmaApp extends StatelessWidget {
  const KhedmaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthCubit()),
        BlocProvider(create: (context) => FavoritesCubit()),
      ],
      child: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            context.read<FavoritesCubit>().setUserId(state.user.id);
          } else if (state is AuthInitial) {
            context.read<FavoritesCubit>().setUserId(null);
          }
        },
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          initialRoute: AppRoutes.splash,

          routes: {
            AppRoutes.splash: (context) => const SplashScreen(),

            AppRoutes.login: (context) => const LoginScreen(),

            AppRoutes.workerRegistration: (context) {
              final authState = context.read<AuthCubit>().state;

              if (authState is AuthAuthenticated) {
                return WorkerRegistrationScreen(user: authState.user);
              }

              return const LoginScreen();
            },

            AppRoutes.home: (context) => BlocProvider(
              create: (context) => HomeCubit()..getWorkers(),
              child: const HomeScreen(),
            ),

            AppRoutes.workerDashboard: (context) {
              final authState = context.read<AuthCubit>().state;

              if (authState is AuthAuthenticated) {
                return BlocProvider(
                  create: (context) =>
                      WorkerDashboardCubit()
                        ..getWorkerDataByUserId(authState.user.id),
                  child: WorkerDashboardScreen(),
                );
              }

              return const LoginScreen();
            },

            AppRoutes.search: (context) => const SearchScreen(),

            AppRoutes.customerProfile: (context) =>
                const CustomerProfileScreen(),

            AppRoutes.favorites: (context) => const FavoritesScreen(),

            AppRoutes.adminDashboard: (context) => const AdminDashboardScreen(),
          },
        ),
      ),
    );
  }
}
