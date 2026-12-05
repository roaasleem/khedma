import 'package:khedma/core/models/worker_model.dart';
import 'package:khedma/core/models/service_request_model.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<WorkerModel> workers;
  final List<ServiceRequestModel> requests;

  HomeLoaded(this.workers, {this.requests = const []});
}

class HomeError extends HomeState {
  final String message;

  HomeError(this.message);
}
