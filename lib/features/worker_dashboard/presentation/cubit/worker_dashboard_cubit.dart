
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:khedma/core/enums/worker_status.dart';
import 'package:khedma/core/network/worker_api_service.dart';

import 'worker_dashboard_state.dart';

class WorkerDashboardCubit extends Cubit<WorkerDashboardState> {
  WorkerDashboardCubit() : super(WorkerDashboardInitial());

  final WorkerApiService workerApiService = WorkerApiService();

  Timer? _refreshTimer;
  String? _workerId;

  bool _isFetching = false;
  bool _isUpdating = false;

  // Get worker data using the logged-in user's ID.
  Future<void> getWorkerDataByUserId(String userId) async {
    try {
      emit(WorkerDashboardLoading());

      final workers = await workerApiService.getWorkers();

      final userWorkers = workers
          .where((worker) => worker.userId == userId)
          .toList();

      if (userWorkers.isEmpty) {
        emit(WorkerDashboardError('Worker profile not found.'));
        return;
      }

      // Prefer the approved worker profile.
      // If none is approved, use the first available profile.
      final worker = userWorkers.firstWhere(
        (worker) => worker.status == WorkerStatus.approved,
        orElse: () => userWorkers.first,
      );

      await getWorkerData(worker.id);
    } catch (e) {
      emit(WorkerDashboardError(_friendlyError(e)));
    }
  }

  // Get worker data and start automatic refreshing.
  Future<void> getWorkerData(String id) async {
    _workerId = id;
    _refreshTimer?.cancel();

    await _fetchWorkerData(id, showLoading: true);

    _refreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (timer) {
        _fetchWorkerData(id, showLoading: false);
      },
    );
  }

  // Retry fetching worker data.
  void retry() {
    final id = _workerId;

    if (id != null) {
      getWorkerData(id);
    }
  }

  // Fetch the latest worker data.
  Future<void> _fetchWorkerData(
    String id, {
    required bool showLoading,
  }) async {
    if (_isFetching || _isUpdating) return;

    _isFetching = true;

    if (showLoading) {
      emit(WorkerDashboardLoading());
    }

    try {
      final worker = await workerApiService.getWorkerById(id);
      emit(WorkerDashboardSuccess(worker));
    } catch (e) {
      if (showLoading || state is! WorkerDashboardSuccess) {
        emit(WorkerDashboardError(_friendlyError(e)));
      }
    } finally {
      _isFetching = false;
    }
  }

  // Update worker profile using partial changes.
  Future<bool> updateWorkerProfile(
    String id,
    Map<String, dynamic> changes,
  ) async {
    if (_isUpdating || _isFetching) return false;

    _isUpdating = true;

    try {
      final updatedWorker = await workerApiService.updateWorker(
        id,
        changes,
      );

      emit(WorkerDashboardSuccess(updatedWorker));
      return true;
    } catch (e) {
      return false;
    } finally {
      _isUpdating = false;
    }
  }

  // Approve or reject a customer service request.
  Future<bool> respondToServiceRequest({
    required String requestId,
    required String status,
  }) async {
    final workerId = _workerId;

    if (workerId == null || _isUpdating || _isFetching) {
      return false;
    }

    if (status != 'approved' && status != 'rejected') {
      return false;
    }

    _isUpdating = true;

    try {
      final updatedWorker =
          await workerApiService.respondToServiceRequest(
        workerId: workerId,
        requestId: requestId,
        status: status,
      );

      emit(WorkerDashboardSuccess(updatedWorker));
      return true;
    } catch (e) {
      return false;
    } finally {
      _isUpdating = false;
    }
  }

  // Convert technical errors into user-friendly messages.
  String _friendlyError(Object e) {
    if (e is DioException) {
      switch (e.type) {
        case DioExceptionType.connectionError:
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'No internet connection. Please check your connection and try again.';
        default:
          break;
      }
    }

    return 'Something went wrong. Please try again.';
  }

  @override
  Future<void> close() {
    _refreshTimer?.cancel();
    return super.close();
  }
}
