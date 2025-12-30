import 'package:equatable/equatable.dart';
import 'location_model.dart';

/// Request model for customer delivery/errand requests
class RequestModel extends Equatable {
  final String requestId;
  final String customerId;
  final LocationModel pickupLocation;
  final LocationModel dropoffLocation;
  final String itemDescription;
  final int requestedTime;
  final String status; // 'pending', 'assigned', 'in_progress', 'completed', 'cancelled'
  final String? assignedAgentId;
  final int createdAt;
  final double estimatedFee;
  final String? paymentMethod; // 'cashOnDelivery', 'bankTransfer', etc.
  final String? paymentStatus; // 'pending', 'processing', 'completed', 'failed'
  final String? paymentId;

  const RequestModel({
    required this.requestId,
    required this.customerId,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.itemDescription,
    required this.requestedTime,
    required this.status,
    this.assignedAgentId,
    required this.createdAt,
    required this.estimatedFee,
    this.paymentMethod,
    this.paymentStatus,
    this.paymentId,
  });

  /// Creates a RequestModel from JSON
  factory RequestModel.fromJson(Map<String, dynamic> json, String requestId) {
    // Handle payment data which might be a Map or individual fields
    final paymentData = json['payment'] != null 
        ? Map<String, dynamic>.from(json['payment'] as Map)
        : null;
    
    return RequestModel(
      requestId: requestId,
      customerId: json['customerId'] as String,
      pickupLocation: LocationModel.fromJson(
        Map<String, dynamic>.from(json['pickupLocation'] as Map)
      ),
      dropoffLocation: LocationModel.fromJson(
        Map<String, dynamic>.from(json['dropoffLocation'] as Map)
      ),
      itemDescription: json['itemDescription'] as String,
      requestedTime: json['requestedTime'] as int,
      status: json['status'] as String,
      assignedAgentId: json['assignedAgentId'] as String?,
      createdAt: json['createdAt'] as int,
      estimatedFee: (json['estimatedFee'] ?? 0.0).toDouble(),
      paymentMethod: paymentData?['method'] as String?,
      paymentStatus: paymentData?['status'] as String?,
      paymentId: paymentData?['paymentId'] as String?,
    );
  }

  /// Converts RequestModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'pickupLocation': pickupLocation.toJson(),
      'dropoffLocation': dropoffLocation.toJson(),
      'itemDescription': itemDescription,
      'requestedTime': requestedTime,
      'status': status,
      if (assignedAgentId != null) 'assignedAgentId': assignedAgentId,
      'createdAt': createdAt,
      'estimatedFee': estimatedFee,
      if (paymentMethod != null || paymentStatus != null || paymentId != null)
        'payment': {
          if (paymentMethod != null) 'method': paymentMethod,
          if (paymentStatus != null) 'status': paymentStatus,
          if (paymentId != null) 'paymentId': paymentId,
        },
    };
  }

  /// Creates a copy of this RequestModel with optional new values
  RequestModel copyWith({
    String? requestId,
    String? customerId,
    LocationModel? pickupLocation,
    LocationModel? dropoffLocation,
    String? itemDescription,
    int? requestedTime,
    String? status,
    String? assignedAgentId,
    int? createdAt,
    double? estimatedFee,
    String? paymentMethod,
    String? paymentStatus,
    String? paymentId,
  }) {
    return RequestModel(
      requestId: requestId ?? this.requestId,
      customerId: customerId ?? this.customerId,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      dropoffLocation: dropoffLocation ?? this.dropoffLocation,
      itemDescription: itemDescription ?? this.itemDescription,
      requestedTime: requestedTime ?? this.requestedTime,
      status: status ?? this.status,
      assignedAgentId: assignedAgentId ?? this.assignedAgentId,
      createdAt: createdAt ?? this.createdAt,
      estimatedFee: estimatedFee ?? this.estimatedFee,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentId: paymentId ?? this.paymentId,
    );
  }

  /// Checks if request is pending
  bool get isPending => status == 'pending';

  /// Checks if request is assigned
  bool get isAssigned => status == 'assigned';

  /// Checks if request is in progress
  bool get isInProgress => status == 'in_progress';

  /// Checks if request is completed
  bool get isCompleted => status == 'completed';

  /// Checks if request is cancelled
  bool get isCancelled => status == 'cancelled';

  /// Checks if request has an assigned agent
  bool get hasAssignedAgent => assignedAgentId != null;

  /// Checks if payment is pending
  bool get isPaymentPending => paymentStatus == 'pending';

  /// Checks if payment is completed
  bool get isPaymentCompleted => paymentStatus == 'completed';

  @override
  List<Object?> get props => [
        requestId,
        customerId,
        pickupLocation,
        dropoffLocation,
        itemDescription,
        requestedTime,
        status,
        assignedAgentId,
        createdAt,
        estimatedFee,
        paymentMethod,
        paymentStatus,
        paymentId,
      ];

  @override
  String toString() {
    return 'RequestModel(requestId: $requestId, customerId: $customerId, status: $status, assignedAgentId: $assignedAgentId)';
  }
}
