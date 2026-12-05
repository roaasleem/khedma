import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:khedma/core/network/worker_api_service.dart';
import 'package:khedma/features/worker_details/presentation/cubit/worker_details_state.dart';
import 'package:khedma/core/models/service_request_model.dart';

class WorkerDetailsCubit extends Cubit<WorkerDetailsState> {
  final WorkerApiService _api;

  WorkerDetailsCubit(this._api) : super(const WorkerDetailsLoading());

  Future<void> load(String workerId) async {
    emit(const WorkerDetailsLoading());
    try {
      final worker = await _api.getWorkerById(workerId);
      emit(WorkerDetailsLoaded(worker));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        emit(const WorkerDetailsEmpty());
      } else if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        emit(
          const WorkerDetailsError(
            'No internet connection. Please check your network and try again.',
          ),
        );
      } else {
        emit(
          const WorkerDetailsError(
            'Something went wrong while loading the profile. Please try again.',
          ),
        );
      }
    } catch (_) {
      emit(
        const WorkerDetailsError(
          'Something went wrong while loading the profile. Please try again.',
        ),
      );
    }
  }

  Future<bool> sendServiceRequest({
    required String workerId,
    required ServiceRequestModel request,
  }) async {
    try {
      await _api.addServiceRequest(workerId, request);
      return true;
    } catch (_) {
      return false;
    }
  }
}
