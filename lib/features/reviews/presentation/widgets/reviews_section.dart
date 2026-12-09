
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:khedma/core/models/review_model.dart';
import 'package:khedma/core/models/service_request_model.dart';
import 'package:khedma/core/theme/app_colors.dart';
import 'package:khedma/features/reviews/presentation/cubit/reviews_cubit.dart';
import 'package:khedma/features/reviews/presentation/cubit/reviews_state.dart';

class ReviewsSection extends StatefulWidget {
  final String workerId;
  final String customerId;
  final String customerName;
  final List<ServiceRequestModel> approvedServiceRequests;

  const ReviewsSection({
    super.key,
    required this.workerId,
    required this.customerId,
    required this.customerName,
    required this.approvedServiceRequests,
  });

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  final TextEditingController _commentController =
  TextEditingController();

  double _selectedRating = 0;
  bool _showForm = false;
  bool _isSubmitting = false;
  String? _selectedServiceRequestId;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReviewsCubit()..loadReviews(widget.workerId),
      child: BlocConsumer<ReviewsCubit, ReviewsState>(
        listener: (context, state) {
          if (state is ReviewsLoaded && _isSubmitting) {
            setState(() {
              _isSubmitting = false;
              _showForm = false;
              _selectedRating = 0;
              _selectedServiceRequestId = null;
              _commentController.clear();
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Review added successfully'),
              ),
            );
          }

          if (state is ReviewsLoadedWithError && _isSubmitting) {
            setState(() {
              _isSubmitting = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }

          if (state is ReviewsError && _isSubmitting) {
            setState(() {
              _isSubmitting = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is ReviewsLoading || state is ReviewsInitial) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is ReviewsError) {
            return Column(
              children: [
                Text(state.message),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    context
                        .read<ReviewsCubit>()
                        .loadReviews(widget.workerId);
                  },
                  child: const Text('Retry'),
                ),
              ],
            );
          }

          if (state is ReviewsLoaded) {
            return _buildReviewsContent(
              context,
              state.reviews,
              state.averageRating,
            );
          }

          if (state is ReviewsLoadedWithError) {
            return _buildReviewsContent(
              context,
              state.reviews,
              state.averageRating,
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  List<ServiceRequestModel> _getAvailableRequests(
      List<ReviewModel> reviews,
      ) {
    final reviewedRequestIds = reviews
        .map((review) => review.serviceRequestId)
        .toSet();

    return widget.approvedServiceRequests.where((request) {
      return request.customerId == widget.customerId &&
          request.status.toLowerCase() == 'approved' &&
          request.id.isNotEmpty &&
          !reviewedRequestIds.contains(request.id);
    }).toList();
  }

  Widget _buildReviewsContent(
      BuildContext context,
      List<ReviewModel> reviews,
      double averageRating,
      ) {
    final availableRequests = _getAvailableRequests(reviews);

    final selectedRequestId =
    availableRequests.any(
          (request) => request.id == _selectedServiceRequestId,
    )
        ? _selectedServiceRequestId
        : (availableRequests.isNotEmpty
        ? availableRequests.first.id
        : null);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reviews & Ratings',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.star,
                color: Colors.amber,
                size: 30,
              ),
              const SizedBox(width: 8),
              Text(
                averageRating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '(${reviews.length} reviews)',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (reviews.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No reviews yet',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ),
              ),
            )
          else
            ...reviews.map(
                  (review) => Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.customerName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: List.generate(
                        5,
                            (index) => Icon(
                          index < review.rating
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      review.comment,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (widget.customerId.isNotEmpty &&
              availableRequests.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting
                    ? null
                    : () {
                  setState(() {
                    _showForm = !_showForm;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Add Review'),
              ),
            ),
          ] else if (widget.customerId.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'You have no approved service requests available for review.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
          if (_showForm && availableRequests.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'Select Service Request',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedRequestId,
              isExpanded: true,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              items: availableRequests.map((request) {
                return DropdownMenuItem<String>(
                  value: request.id,
                  child: Text(
                    request.service,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: _isSubmitting
                  ? null
                  : (value) {
                setState(() {
                  _selectedServiceRequestId = value;
                });
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Your Rating',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(
                5,
                    (index) => IconButton(
                  onPressed: _isSubmitting
                      ? null
                      : () {
                    setState(() {
                      _selectedRating = index + 1.0;
                    });
                  },
                  icon: Icon(
                    index < _selectedRating
                        ? Icons.star
                        : Icons.star_border,
                    color: Colors.amber,
                    size: 32,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _commentController,
              maxLines: 4,
              enabled: !_isSubmitting,
              decoration: InputDecoration(
                hintText: 'Write your review...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting
                    ? null
                    : () => _submitReview(
                  context,
                  selectedRequestId,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  _isSubmitting ? 'Submitting...' : 'Submit',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _submitReview(
      BuildContext context,
      String? serviceRequestId,
      ) {
    final comment = _commentController.text.trim();

    if (serviceRequestId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a service request'),
        ),
      );
      return;
    }

    if (_selectedRating == 0 || comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select stars and write a review',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    context.read<ReviewsCubit>().addReview(
      workerId: widget.workerId,
      serviceRequestId: serviceRequestId,
      customerId: widget.customerId,
      customerName: widget.customerName,
      rating: _selectedRating,
      comment: comment,
    );
  }
}
