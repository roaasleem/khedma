class ServiceRequestModel {
  final String id;
  final String workerName;
  final String workerPhone;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String customerArea;
  final String service;
  final String status;
  final String? respondedAt;

  ServiceRequestModel({
    required this.id,
    required this.workerName,
    this.workerPhone = '',
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.customerArea,
    required this.service,
    this.status = 'pending',
    this.respondedAt,
  });

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) {
    return ServiceRequestModel(
      id: json['id']?.toString() ?? '',
      workerName: json['workerName']?.toString() ?? '',
      workerPhone: json['workerPhone']?.toString() ?? '',
      customerId: json['customerId']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      customerPhone: json['customerPhone']?.toString() ?? '',
      customerArea: json['customerArea']?.toString() ?? '',
      service: json['service']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      respondedAt: json['respondedAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workerName': workerName,
      'workerPhone': workerPhone,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerArea': customerArea,
      'service': service,
      'status': status,
      'respondedAt': respondedAt,
    };
  }
}
