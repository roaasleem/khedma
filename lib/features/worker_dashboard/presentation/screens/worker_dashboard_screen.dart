
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:khedma/core/theme/app_colors.dart';
import 'package:khedma/core/enums/worker_status.dart';
import 'package:khedma/core/routes/app_routes.dart';

import 'package:khedma/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:khedma/features/worker_dashboard/presentation/screens/edit_worker_profile_screen.dart';
import 'package:khedma/features/worker_dashboard/presentation/cubit/worker_dashboard_cubit.dart';
import 'package:khedma/features/worker_dashboard/presentation/cubit/worker_dashboard_state.dart';

class WorkerDashboardScreen extends StatefulWidget {
  const WorkerDashboardScreen({super.key});

  @override
  State<WorkerDashboardScreen> createState() =>
      _WorkerDashboardScreenState();
}

class _WorkerDashboardScreenState extends State<WorkerDashboardScreen> {
  int _selectedIndex = 0;
  String _selectedRequestStatus = 'pending';

  final Set<String> _processingRequestIds = {};

  Future<void> _showLogoutConfirmation(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Log out'),
          content: const Text('Are you sure you want to log out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Log out'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true && context.mounted) {
      context.read<AuthCubit>().logOut();

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.splash,
        (route) => false,
      );
    }
  }

  Future<void> _respondToRequest({
    required BuildContext context,
    required String requestId,
    required String status,
  }) async {
    if (_processingRequestIds.contains(requestId)) return;

    setState(() {
      _processingRequestIds.add(requestId);
    });

    final success = await context
        .read<WorkerDashboardCubit>()
        .respondToServiceRequest(
          requestId: requestId,
          status: status,
        );

    if (!mounted) return;

    setState(() {
      _processingRequestIds.remove(requestId);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? status == 'approved'
                  ? 'Service request approved successfully.'
                  : 'Service request rejected.'
              : 'Could not update the request. Please try again.',
        ),
        backgroundColor:
            success ? AppColors.success : AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WorkerDashboardCubit, WorkerDashboardState>(
      listenWhen: (previous, current) {
        if (current is WorkerDashboardError) {
          return previous is! WorkerDashboardError;
        }

        if (previous is WorkerDashboardSuccess &&
            current is WorkerDashboardSuccess) {
          return previous.worker.status != current.worker.status;
        }

        return false;
      },
      listener: (context, state) {
        if (state is WorkerDashboardError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        } else if (state is WorkerDashboardSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Application status updated'),
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is WorkerDashboardLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is WorkerDashboardSuccess) {
          final worker = state.worker;

          String statusText;
          Color statusColor;

          if (worker.status == WorkerStatus.approved) {
            statusText = 'Approved';
            statusColor = AppColors.success;
          } else if (worker.status == WorkerStatus.rejected) {
            statusText = 'Rejected';
            statusColor = AppColors.error;
          } else {
            statusText = 'Pending';
            statusColor = AppColors.warning;
          }

          final filteredRequests = worker.serviceRequests
              .where(
                (request) =>
                    request.status.toLowerCase() ==
                    _selectedRequestStatus,
              )
              .toList();

          return Scaffold(
            body: _selectedIndex == 0
                ? SafeArea(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Worker header
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 28,
                            ),
                            decoration: const BoxDecoration(
                              color: Color.fromRGBO(8, 102, 198, 1),
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(24),
                                bottomRight: Radius.circular(24),
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 32,
                                  backgroundColor: AppColors.white,
                                  backgroundImage: worker.avatar.isNotEmpty
                                      ? NetworkImage(worker.avatar)
                                      : null,
                                  child: worker.avatar.isEmpty
                                      ? const Icon(
                                          Icons.person,
                                          color: AppColors.primaryColor,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Welcome, ${worker.name}',
                                        style: const TextStyle(
                                          color: AppColors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '${worker.profession} - ${worker.area}',
                                        style: const TextStyle(
                                          color: AppColors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    _showLogoutConfirmation(context);
                                  },
                                  icon: const Icon(
                                    Icons.logout,
                                    color: Colors.white,
                                  ),
                                  tooltip: 'Logout',
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Rating and reviews
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 80,
                                  margin: const EdgeInsets.only(left: 16),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.border,
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.black.withOpacity(0.04),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      const Text(
                                        'Your Rating',
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        worker.rating.toStringAsFixed(1),
                                        style: const TextStyle(
                                          color: AppColors.primaryColor,
                                          fontSize: 21,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  height: 80,
                                  margin: const EdgeInsets.only(right: 16),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.border,
                                      width: 2,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      const Text(
                                        'Reviews',
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        worker.reviews.length.toString(),
                                        style: const TextStyle(
                                          color: AppColors.primaryColor,
                                          fontSize: 21,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Worker application status
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Application Status',
                                  style: TextStyle(
                                    color: AppColors.primaryColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  statusText,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: statusColor,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Service requests section
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Service Requests',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Request status filters
                                Row(
                                  children: [
                                    _buildRequestFilter('pending', 'Pending'),
                                    const SizedBox(width: 8),
                                    _buildRequestFilter('approved', 'Approved'),
                                    const SizedBox(width: 8),
                                    _buildRequestFilter('rejected', 'Rejected'),
                                  ],
                                ),

                                const SizedBox(height: 16),

                                if (filteredRequests.isEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: const Column(
                                      children: [
                                        Icon(
                                          Icons.inbox_outlined,
                                          size: 42,
                                          color: AppColors.textSecondary,
                                        ),
                                        SizedBox(height: 10),
                                        Text(
                                          'No service requests found.',
                                          style: TextStyle(
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  ...filteredRequests.map(
                                    (request) => _buildRequestCard(
                                      context,
                                      request: request,
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  )
                : EditWorkerProfileScreen(
                    key: const ValueKey('worker_profile'),
                    worker: worker,
                    embedded: true,
                  ),
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view_outlined),
                  label: 'Dashboard',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  label: 'Profile',
                ),
              ],
              selectedItemColor: AppColors.primaryColor,
              unselectedItemColor: AppColors.textSecondary,
              backgroundColor: AppColors.white,
              type: BottomNavigationBarType.fixed,
              elevation: 8,
            ),
          );
        }

        if (state is WorkerDashboardError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 48,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<WorkerDashboardCubit>().retry(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return const Scaffold();
      },
    );
  }

  Widget _buildRequestFilter(String status, String label) {
    final isSelected = _selectedRequestStatus == status;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedRequestStatus = status;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryColor
                : AppColors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.primaryColor),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? AppColors.white
                  : AppColors.primaryColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRequestCard(
    BuildContext context, {
    required dynamic request,
  }) {
    final status = request.status.toLowerCase();
    final isPending = status == 'pending';
    final isProcessing = _processingRequestIds.contains(request.id);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.person_outline,
                color: AppColors.primaryColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  request.customerName.isEmpty
                      ? 'Customer'
                      : request.customerName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                status[0].toUpperCase() + status.substring(1),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: status == 'approved'
                      ? AppColors.success
                      : status == 'rejected'
                          ? AppColors.error
                          : AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _requestInfo(Icons.build_outlined, 'Service', request.service),
          _requestInfo(
            Icons.phone_outlined,
            'Phone',
            request.customerPhone.isEmpty
                ? 'Not provided'
                : request.customerPhone,
          ),
          _requestInfo(
            Icons.location_on_outlined,
            'Area',
            request.customerArea.isEmpty
                ? 'Not provided'
                : request.customerArea,
          ),
          if (isPending) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: isProcessing
                        ? null
                        : () => _respondToRequest(
                              context: context,
                              requestId: request.id,
                              status: 'approved',
                            ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: AppColors.white,
                    ),
                    child: isProcessing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : const Text('Approve'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: isProcessing
                        ? null
                        : () => _respondToRequest(
                              context: context,
                              requestId: request.id,
                              status: 'rejected',
                            ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _requestInfo(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
