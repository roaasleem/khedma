
import 'package:khedma/core/models/worker_model.dart';
import 'package:khedma/core/models/service_request_model.dart';

import 'api_client.dart';

class WorkerApiService {
  Future<List<WorkerModel>> getWorkers() async {
    final response = await ApiClient.dio.get('/workers');
    final data = response.data;

    if (data is! List) {
      throw const FormatException(
        'Expected the workers response to be a list.',
      );
    }

    return data
        .map((worker) => WorkerModel.fromJson(_asJsonMap(worker)))
        .toList();
  }

  Future<WorkerModel> getWorkerById(String id) async {
    final response = await ApiClient.dio.get('/workers/$id');

    return WorkerModel.fromJson(_asJsonMap(response.data));
  }

  Future<WorkerModel> createWorker(Map<String, dynamic> workerData) async {
    final userId = workerData['userId']?.toString();

    if (userId == null || userId.isEmpty) {
      throw Exception('User ID is required.');
    }

    final workers = await getWorkers();
    final alreadyExists = workers.any((worker) => worker.userId == userId);

    if (alreadyExists) {
      throw Exception('A worker profile already exists for this account.');
    }

    final response = await ApiClient.dio.post('/workers', data: workerData);

    return WorkerModel.fromJson(_asJsonMap(response.data));
  }

  Future<WorkerModel> updateWorker(
    String id,
    Map<String, dynamic> workerData,
  ) async {
    final response = await ApiClient.dio.patch(
      '/workers/$id',
      data: workerData,
    );

    return WorkerModel.fromJson(_asJsonMap(response.data));
  }

  // Add a service request.
  Future<void> addServiceRequest(
    String workerId,
    ServiceRequestModel request,
  ) async {
    final worker = await getWorkerById(workerId);

    final updatedRequests = [...worker.serviceRequests, request];

    await updateWorker(workerId, {
      'serviceRequests':
          updatedRequests.map((request) => request.toJson()).toList(),
    });
  }

  // Update a service request status.
  Future<void> updateServiceRequestStatus(
    String workerId,
    String requestId,
    String status,
  ) async {
    if (status != 'approved' && status != 'rejected') {
      throw ArgumentError(
        'Request status must be approved or rejected.',
      );
    }

    final worker = await getWorkerById(workerId);

    final requestExists = worker.serviceRequests.any(
      (request) => request.id == requestId,
    );

    if (!requestExists) {
      throw Exception('Service request not found.');
    }

    final updatedRequests = worker.serviceRequests.map((request) {
      if (request.id == requestId) {
        return ServiceRequestModel(
          id: request.id,
          workerName: request.workerName,
          workerPhone: request.workerPhone,
          customerId: request.customerId,
          customerName: request.customerName,
          customerPhone: request.customerPhone,
          customerArea: request.customerArea,
          service: request.service,
          status: status,
          respondedAt: DateTime.now().toIso8601String(),
        );
      }

      return request;
    }).toList();

    await updateWorker(workerId, {
      'serviceRequests':
          updatedRequests.map((request) => request.toJson()).toList(),
    });
  }

  // Get customer requests without deleting them from the worker's data.
  Future<List<ServiceRequestModel>> getCustomerRequests(
    String customerId,
  ) async {
    final workers = await getWorkers();

    final now = DateTime.now();
    final List<ServiceRequestModel> customerRequests = [];

    for (final worker in workers) {
      final visibleRequests = worker.serviceRequests.where((request) {
        final status = request.status.toLowerCase();

        // Rejected requests are hidden from the customer.
        // Rejected requests remain visible for 3 days.
if (status == 'rejected') {
  final respondedAt = DateTime.tryParse(
    request.respondedAt ?? '',
  );

  if (respondedAt == null) {
    return true;
  }

  return now.difference(respondedAt).inDays < 3;
}

        // Pending requests remain visible.
        if (status == 'pending') {
          return true;
        }

        // Approved requests remain visible for 3 days.
        if (status == 'approved') {
          final respondedAt = DateTime.tryParse(
            request.respondedAt ?? '',
          );

          if (respondedAt == null) {
            return true;
          }

          return now.difference(respondedAt).inDays < 3;
        }

        return false;
      });

      customerRequests.addAll(
        visibleRequests.where(
          (request) => request.customerId == customerId,
        ),
      );
    }

    return customerRequests;
  }

  // Worker dashboard: approve or reject a request.
  Future<WorkerModel> respondToServiceRequest({
    required String workerId,
    required String requestId,
    required String status,
  }) async {
    await updateServiceRequestStatus(
      workerId,
      requestId,
      status,
    );

    return getWorkerById(workerId);
  }

  Future<void> deleteWorker(String id) async {
    await ApiClient.dio.delete('/workers/$id');
  }

  Map<String, dynamic> _asJsonMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    throw const FormatException(
      'Expected a worker response object.',
    );
  }
}
