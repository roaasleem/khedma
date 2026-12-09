
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:khedma/core/models/review_model.dart';
import 'package:khedma/core/models/worker_model.dart';
import 'package:khedma/features/reviews/data/reviews_api_service.dart';

import 'reviews_state.dart';

class ReviewsCubit extends Cubit<ReviewsState> {
  final ReviewsApiService _reviewsApiService;

  ReviewsCubit({ReviewsApiService? reviewsApiService})
      : _reviewsApiService =
      reviewsApiService ?? ReviewsApiService(),
        super(const ReviewsInitial());

  Future<void> loadReviews(String workerId) async {
    emit(const ReviewsLoading());

    try {
      final data =
      await _reviewsApiService.getWorkerReviews(workerId);

      final worker = WorkerModel.fromJson(data);

      final reviews = _convertReviews(worker.reviews, worker.id);
      final averageRating = _calculateAverage(reviews);

      emit(
        ReviewsLoaded(
          reviews: reviews,
          averageRating: averageRating,
        ),
      );
    } catch (e) {
      emit(ReviewsError('Failed to load reviews: $e'));
    }
  }

  Future<void> addReview({
    required String workerId,
    required String serviceRequestId,
    required String customerId,
    required String customerName,
    required double rating,
    required String comment,
  }) async {
    final previousState = state;

    try {
      final data =
      await _reviewsApiService.getWorkerReviews(workerId);

      final worker = WorkerModel.fromJson(data);

      // Verify that the request belongs to this customer
      // and has been approved by the worker.
      final requestExists = worker.serviceRequests.any((request) {
        return request.id == serviceRequestId &&
            request.customerId == customerId &&
            request.status.toLowerCase() == 'approved';
      });

      if (!requestExists) {
        throw Exception(
          'You can only review an approved service request.',
        );
      }

      final updatedReviews =
      List<Map<String, dynamic>>.from(worker.reviews);

      // Each service request can receive only one review.
      final alreadyReviewed = updatedReviews.any((review) {
        return review['serviceRequestId']?.toString() ==
            serviceRequestId;
      });

      if (alreadyReviewed) {
        throw Exception(
          'You have already reviewed this service request.',
        );
      }

      updatedReviews.add({
        'id': DateTime.now().microsecondsSinceEpoch.toString(),
        'serviceRequestId': serviceRequestId,
        'customerId': customerId,
        'customerName': customerName,
        'rating': rating,
        'comment': comment,
        'date': DateTime.now().toIso8601String(),
      });

      final total = updatedReviews.fold<double>(
        0,
            (sum, review) {
          final value = review['rating'];
          final reviewRating =
          value is num ? value.toDouble() : 0.0;
          return sum + reviewRating;
        },
      );

      final averageRating = double.parse(
        (total / updatedReviews.length).toStringAsFixed(1),
      );

      await _reviewsApiService.updateWorkerReviews(
        workerId: workerId,
        reviews: updatedReviews,
        rating: averageRating,
      );

      final reviews = _convertReviews(
        updatedReviews,
        worker.id,
      );

      emit(
        ReviewsLoaded(
          reviews: reviews,
          averageRating: averageRating,
        ),
      );
    } catch (e) {
      final message =
      e.toString().replaceFirst('Exception: ', '');

      if (previousState is ReviewsLoaded) {
        emit(
          ReviewsLoadedWithError(
            reviews: previousState.reviews,
            averageRating: previousState.averageRating,
            message: message,
          ),
        );
      } else if (previousState is ReviewsLoadedWithError) {
        emit(
          ReviewsLoadedWithError(
            reviews: previousState.reviews,
            averageRating: previousState.averageRating,
            message: message,
          ),
        );
      } else {
        emit(ReviewsError(message));
      }
    }
  }

  List<ReviewModel> _convertReviews(
      List<Map<String, dynamic>> data,
      String workerId,
      ) {
    return data.asMap().entries.map((entry) {
      final review = entry.value;
      final ratingValue = review['rating'];

      return ReviewModel(
        id: review['id']?.toString() ?? entry.key.toString(),
        workerId: workerId,
        serviceRequestId:
        review['serviceRequestId']?.toString() ?? '',
        customerId: review['customerId']?.toString() ?? '',
        customerName:
        review['customerName']?.toString() ?? '',
        rating: ratingValue is num
            ? ratingValue.toDouble()
            : double.tryParse(ratingValue?.toString() ?? '') ?? 0,
        comment: review['comment']?.toString() ?? '',
        date: DateTime.tryParse(
          review['date']?.toString() ?? '',
        ) ??
            DateTime(2000),
      );
    }).toList();
  }

  double _calculateAverage(List<ReviewModel> reviews) {
    if (reviews.isEmpty) return 0;

    final total = reviews.fold<double>(
      0,
          (sum, review) => sum + review.rating,
    );

    return total / reviews.length;
  }
}
