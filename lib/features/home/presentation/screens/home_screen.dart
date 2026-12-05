import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:khedma/core/theme/app_colors.dart';
import 'package:khedma/core/models/worker_model.dart';

import 'package:khedma/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:khedma/features/auth/presentation/cubit/auth_state.dart';

import 'package:khedma/features/home/presentation/cubit/home_cubit.dart';
import 'package:khedma/features/home/presentation/cubit/home_state.dart';

import 'package:khedma/features/search/presentation/screens/search_screen.dart';
import 'package:khedma/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:khedma/features/customer_profile/presentation/screens/customer_profile_screen.dart';
import 'package:khedma/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:khedma/features/worker_details/presentation/screens/worker_details_screen.dart';
import 'package:khedma/core/models/service_request_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  bool _shouldShowRequest(ServiceRequestModel request) {
    final status = request.status.toLowerCase();

    if (status == 'pending') return true;

    if (request.respondedAt == null || request.respondedAt!.isEmpty) {
      return true;
    }

    final respondedAt = DateTime.tryParse(request.respondedAt!);

    if (respondedAt == null) return true;

    return DateTime.now().difference(respondedAt).inHours < 72;
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final authState = context.read<AuthCubit>().state;

      if (authState is AuthAuthenticated) {
        context.read<HomeCubit>().getCustomerRequests(authState.user.id);
      }
    });
  }

  final List<Widget> screens = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: IndexedStack(
        index: selectedIndex,
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMyRequestsSection(),
                        const SizedBox(height: 24),
                        _buildWorkersSection(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SearchScreen(),
          const FavoritesScreen(),
          const CustomerProfileScreen(),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildHeader() {
    final authState = context.watch<AuthCubit>().state;

    String firstName = 'there';

    if (authState is AuthAuthenticated) {
      final fullName = authState.user.name.trim();

      if (fullName.isNotEmpty) {
        firstName = fullName.split(RegExp(r'\s+')).first;
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hi, $firstName 👋',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Find the best professionals for you',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 18),
        ],
      ),
    );
  }

  Widget _buildMyRequestsSection() {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state is! HomeLoaded) return const SizedBox.shrink();

        final requests = state.requests.where(_shouldShowRequest).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Requests',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),

            if (requests.isEmpty)
              const Text(
                'You have no service requests yet.',
                style: TextStyle(color: Colors.grey),
              )
            else
              SizedBox(
                height: 145,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final request = requests[index];

                    Color statusColor;
                    IconData statusIcon;

                    switch (request.status.toLowerCase()) {
                      case 'approved':
                        statusColor = Colors.green;
                        statusIcon = Icons.check_circle_outline;
                        break;
                      case 'rejected':
                        statusColor = Colors.red;
                        statusIcon = Icons.cancel_outlined;
                        break;
                      default:
                        statusColor = Colors.orange;
                        statusIcon = Icons.access_time;
                    }

                    return Container(
                      width: 270,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.grey.shade200),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => _showRequestDetails(context, request),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(9),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryColor
                                            .withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.home_repair_service_outlined,
                                        color: AppColors.primaryColor,
                                        size: 22,
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            statusIcon,
                                            size: 14,
                                            color: statusColor,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            request.status.toUpperCase(),
                                            style: TextStyle(
                                              color: statusColor,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  request.workerName,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  request.service,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  void _showRequestDetails(BuildContext context, ServiceRequestModel request) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Request Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Worker: ${request.workerName}'),
              const SizedBox(height: 10),
              Text('Service: ${request.service}'),
              const SizedBox(height: 10),
              Text('Status: ${request.status.toUpperCase()}'),
              const SizedBox(height: 10),
              Text('Customer: ${request.customerName}'),
              const SizedBox(height: 10),
              if (request.status.toLowerCase() == 'approved') ...[
                const SizedBox(height: 10),
                Text(
                  'Worker Phone: ${request.workerPhone.isEmpty ? 'Not available' : request.workerPhone}',
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWorkersSection() {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Explore Professionals',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            if (state is HomeLoading)
              const Center(child: CircularProgressIndicator())
            else if (state is HomeError)
              Center(child: Text(state.message))
            else if (state is HomeLoaded)
              if (state.workers.isEmpty)
                const Center(child: Text('No workers available'))
              else
                ...state.workers.map(
                  (worker) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _WorkerCard(worker: worker),
                  ),
                ),
          ],
        );
      },
    );
  }

  IconData _getWorkerIcon(String profession) {
    switch (profession.toLowerCase()) {
      case 'plumber':
      case 'plumb':
        return Icons.plumbing;

      case 'electrician':
        return Icons.electrical_services;

      case 'carpenter':
        return Icons.handyman;

      case 'painter':
        return Icons.format_paint;

      case 'maintenance':
        return Icons.settings;

      default:
        return Icons.person;
    }
  }

  Widget _buildBottomNavigation() {
    final items = [
      (Icons.home_outlined, 'Home'),
      (Icons.search, 'Search'),
      (Icons.favorite_border, 'Favorites'),
      (Icons.person_outline, 'Profile'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.8)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            children: List.generate(items.length, (index) {
              final isSelected = selectedIndex == index;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      selectedIndex = index;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          items[index].$1,
                          color: isSelected
                              ? AppColors.primaryColor
                              : AppColors.textSecondary,
                          size: 24,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          items[index].$2,
                          style: TextStyle(
                            fontSize: 11,
                            color: isSelected
                                ? AppColors.primaryColor
                                : AppColors.textSecondary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _ServiceItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool isSelected;

  const _ServiceItem({
    required this.title,
    required this.icon,
    required this.onTap,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 75,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryColor
                    : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : AppColors.primaryColor,
                size: 22,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: isSelected
                    ? AppColors.primaryColor
                    : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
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
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkerDetailsScreen(workerId: worker.id),
          ),
        );

        final authState = context.read<AuthCubit>().state;

        if (authState is AuthAuthenticated) {
          await context.read<HomeCubit>().getCustomerRequests(
            authState.user.id,
          );
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 0.7),
        ),
        child: Row(
          children: [
            ClipOval(
              child: Container(
                width: 54,
                height: 54,
                color: AppColors.primaryLight,
                child: worker.avatar.trim().isEmpty
                    ? const Icon(Icons.person, color: AppColors.primaryColor)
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
                      const Icon(Icons.star, color: Colors.amber, size: 14),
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
