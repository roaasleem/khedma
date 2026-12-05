import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:khedma/core/enums/worker_status.dart';
import 'package:khedma/core/models/worker_model.dart';
import 'package:khedma/core/models/service_request_model.dart';
import 'package:khedma/core/network/worker_api_service.dart';
import 'package:khedma/features/home/presentation/cubit/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  final WorkerApiService workerApiService = WorkerApiService();

  List<WorkerModel> allWorkers = [];
  List<ServiceRequestModel> customerRequests = [];

  String? selectedCategory;

  Future<void> getWorkers() async {
    emit(HomeLoading());

    try {
      final workers = await workerApiService.getWorkers();

      allWorkers = workers
          .where((worker) => worker.status == WorkerStatus.approved)
          .toList();

      selectedCategory = null;

      emit(
        HomeLoaded(
          List.from(allWorkers),
          requests: List.from(customerRequests),
        ),
      );
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> getCustomerRequests(String customerId) async {
    try {
      customerRequests = await workerApiService.getCustomerRequests(customerId);

      final currentWorkers = state is HomeLoaded
          ? (state as HomeLoaded).workers
          : allWorkers;

      emit(
        HomeLoaded(
          List.from(currentWorkers),
          requests: List.from(customerRequests),
        ),
      );
    } catch (e) {
      // Keep current home content.
    }
  }

  void filterByCategory(String category) {
    if (selectedCategory == category) {
      selectedCategory = null;

      emit(
        HomeLoaded(
          List.from(allWorkers),
          requests: List.from(customerRequests),
        ),
      );
      return;
    }

    selectedCategory = category;

    final filteredWorkers = allWorkers.where((worker) {
      final profession = worker.profession.trim().toLowerCase();
      final selected = category.trim().toLowerCase();

      return profession == selected ||
          (profession == 'plumb' && selected == 'plumber');
    }).toList();

    emit(HomeLoaded(filteredWorkers, requests: List.from(customerRequests)));
  }
}
