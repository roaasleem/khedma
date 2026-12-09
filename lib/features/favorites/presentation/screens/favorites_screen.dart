
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:khedma/core/theme/app_colors.dart';
import 'package:khedma/core/models/worker_model.dart';

import 'package:khedma/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:khedma/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:khedma/features/favorites/presentation/widgets/favorite_button.dart';

import 'package:khedma/features/worker_details/presentation/screens/worker_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text('Favorites'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state.errorMessage != null) {
            return _MessageState(
              message: state.errorMessage!,
              icon: state.requiresLogin
                  ? Icons.lock_outline
                  : Icons.error_outline,
              showRetry: !state.requiresLogin,
            );
          }

          if (state.favorites.isEmpty) {
            return const _EmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 20,
            ),
            itemCount: state.favorites.length,
            itemBuilder: (context, index) {
              final worker = state.favorites[index];

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _WorkerCard(worker: worker),
              );
            },
          );
        },
      ),
    );
  }
}

class _WorkerCard extends StatelessWidget {
  final WorkerModel worker;

  const _WorkerCard({required this.worker});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkerDetailsScreen(
              workerId: worker.id,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.border,
            width: 0.7,
          ),
        ),
        child: Row(
          children: [
            ClipOval(
              child: Container(
                width: 54,
                height: 54,
                color: AppColors.primaryLight,
                child: worker.avatar.trim().isEmpty
                    ? const Icon(
                  Icons.person,
                  color: AppColors.primaryColor,
                )
                    : Image.network(
                  worker.avatar,
                  width: 54,
                  height: 54,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.person,
                      color: AppColors.primaryColor,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    worker.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(worker.profession),
                  const SizedBox(height: 5),
                  Text(worker.area),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 14,
                      ),
                      Text(' ${worker.rating}'),
                    ],
                  ),
                ],
              ),
            ),
            FavoriteButton(worker: worker),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.favorite_border,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          const Text(
            'No favorites yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the heart on any worker to save them here.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  final String message;
  final IconData icon;
  final bool showRetry;

  const _MessageState({
    required this.message,
    required this.icon,
    required this.showRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            if (showRetry) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  context.read<FavoritesCubit>().loadFavorites();
                },
                child: const Text('Try Again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
