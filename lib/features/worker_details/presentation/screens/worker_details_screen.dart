
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:khedma/core/models/worker_model.dart';
import 'package:khedma/core/network/worker_api_service.dart';
import 'package:khedma/core/models/service_request_model.dart';

import 'package:khedma/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:khedma/features/auth/presentation/cubit/auth_state.dart';

import 'package:khedma/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:khedma/features/reviews/presentation/widgets/reviews_section.dart';

import 'package:khedma/features/worker_details/presentation/cubit/worker_details_cubit.dart';
import 'package:khedma/features/worker_details/presentation/cubit/worker_details_state.dart';

class WorkerDetailsScreen extends StatelessWidget {
  final String workerId;

  const WorkerDetailsScreen({super.key, required this.workerId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkerDetailsCubit(WorkerApiService())..load(workerId),
      child: _WorkerDetailsView(workerId: workerId),
    );
  }
}

class _WorkerDetailsView extends StatelessWidget {
  final String workerId;

  const _WorkerDetailsView({required this.workerId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkerDetailsCubit, WorkerDetailsState>(
      builder: (context, state) {
        final loaded = state is WorkerDetailsLoaded ? state.worker : null;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Professional profile'),
            centerTitle: false,
            actions: [
              if (loaded != null) FavoriteButton(worker: loaded),
            ],
          ),
          body: switch (state) {
            WorkerDetailsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkerDetailsEmpty() => const _Message(
              icon: Icons.person_off_outlined,
              text: 'This worker is no longer available.',
            ),
            WorkerDetailsError(:final message) => _Message(
              icon: Icons.error_outline,
              text: message,
              onRetry: () {
                context.read<WorkerDetailsCubit>().load(workerId);
              },
            ),
            WorkerDetailsLoaded(:final worker) => _buildLoadedContent(
              context,
              worker,
            ),
          },
          bottomNavigationBar: loaded == null
              ? null
              : ServiceRequestBar(worker: loaded),
        );
      },
    );
  }

  Widget _buildLoadedContent(BuildContext context, WorkerModel worker) {
    return RefreshIndicator(
      onRefresh: () {
        return context.read<WorkerDetailsCubit>().load(workerId);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WorkerHeaderCard(worker: worker),
          const SizedBox(height: 16),
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              final isAuthenticated = authState is AuthAuthenticated;

              return ReviewsSection(
                workerId: worker.id,
                customerId: isAuthenticated ? authState.user.id : '',
                customerName:
                isAuthenticated ? authState.user.name : 'Guest',
                approvedServiceRequests: worker.serviceRequests
                    .where(
                      (request) =>
                  request.status.toLowerCase() == 'approved',
                )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  const _Message({
    required this.icon,
    required this.text,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class WorkerHeaderCard extends StatelessWidget {
  final WorkerModel worker;

  const WorkerHeaderCard({super.key, required this.worker});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: worker.avatar.isEmpty
                    ? Container(
                  width: 72,
                  height: 72,
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  child: Icon(
                    Icons.person,
                    color: theme.colorScheme.primary,
                  ),
                )
                    : Image.network(
                  worker.avatar,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 72,
                      height: 72,
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      child: Icon(
                        Icons.person,
                        color: theme.colorScheme.primary,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      worker.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      worker.profession,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    if (worker.specialty.trim().isNotEmpty)
                      Text(
                        worker.specialty,
                        style: theme.textTheme.bodySmall,
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            worker.area,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _Stat(
                value: worker.reviews.isEmpty
                    ? 'No ratings'
                    : '${worker.rating.toStringAsFixed(1)} / 5',
                label: '${worker.reviews.length} reviews',
              ),
              _Stat(
                value: '${worker.experience} years',
                label: 'Experience',
              ),
            ],
          ),
          if (worker.bio.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'About',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              worker.bio,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class ServiceRequestBar extends StatefulWidget {
  final WorkerModel worker;

  const ServiceRequestBar({super.key, required this.worker});

  @override
  State<ServiceRequestBar> createState() => _ServiceRequestBarState();
}

class _ServiceRequestBarState extends State<ServiceRequestBar> {
  final TextEditingController _serviceController =
  TextEditingController();

  bool _isSending = false;
  bool _hasPendingRequest = false;

  @override
  void initState() {
    super.initState();
    _checkPendingRequest();
  }

  void _checkPendingRequest() {
    final authState = context.read<AuthCubit>().state;

    if (authState is AuthAuthenticated) {
      _hasPendingRequest = widget.worker.serviceRequests.any(
            (request) =>
        request.customerId == authState.user.id &&
            request.status.toLowerCase() == 'pending',
      );
    }
  }

  @override
  void dispose() {
    _serviceController.dispose();
    super.dispose();
  }

  Future<void> _sendRequest() async {
    if (_hasPendingRequest) return;

    final description = _serviceController.text.trim();

    if (description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please describe the service you need.'),
        ),
      );
      return;
    }

    final authState = context.read<AuthCubit>().state;

    if (authState is! AuthAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first.')),
      );
      return;
    }

    setState(() => _isSending = true);

    final request = ServiceRequestModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      customerId: authState.user.id,
      workerName: widget.worker.name,
      workerPhone: widget.worker.phone,
      customerName: authState.user.name,
      customerPhone: authState.user.phone,
      customerArea: '',
      service: description,
    );

    final success =
    await context.read<WorkerDetailsCubit>().sendServiceRequest(
      workerId: widget.worker.id,
      request: request,
    );

    if (!mounted) return;

    setState(() {
      _isSending = false;

      if (success) {
        _hasPendingRequest = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Your request has been sent successfully.'
              : 'Failed to send request. Please try again.',
        ),
      ),
    );

    if (success) {
      _serviceController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_hasPendingRequest) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'You already have a pending request with this professional.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.deepOrange,
                    fontSize: 13,
                  ),
                ),
              ),
            ] else ...[
              TextField(
                controller: _serviceController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Describe the service you need...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: (_isSending || _hasPendingRequest)
                    ? null
                    : _sendRequest,
                icon: _isSending
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.send),
                label: Text(
                  _isSending
                      ? 'Sending...'
                      : _hasPendingRequest
                      ? 'Request Pending'
                      : 'Send Request',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
