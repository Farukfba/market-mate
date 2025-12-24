import 'package:equatable/equatable.dart';
import 'location_model.dart';

/// Agent model with verification details
class AgentModel extends Equatable {
  final String agentId;
  final String userId;
  final String verificationStatus; // 'pending', 'approved', 'rejected'
  final AgentDocuments documents;
  final bool availability;
  final LocationModel? currentLocation;
  final double rating;
  final int totalRatings;
  final int completedTasks;
  final List<String> serviceAreas;

  const AgentModel({
    required this.agentId,
    required this.userId,
    required this.verificationStatus,
    required this.documents,
    required this.availability,
    this.currentLocation,
    required this.rating,
    required this.totalRatings,
    required this.completedTasks,
    required this.serviceAreas,
  });

  /// Creates an AgentModel from JSON
  factory AgentModel.fromJson(Map<String, dynamic> json, String agentId) {
    try {
      return AgentModel(
        agentId: agentId,
        userId: json['userId'] as String? ?? '',
        verificationStatus: json['verificationStatus'] as String? ?? 'pending',
        documents: json['documents'] != null
            ? AgentDocuments.fromJson(json['documents'] as Map<String, dynamic>)
            : const AgentDocuments(
                ninNumber: '',
                bankName: '',
                accountNumber: '',
                accountName: '',
              ),
        availability: json['availability'] as bool? ?? false,
        currentLocation: json['currentLocation'] != null
            ? LocationModel.fromJson(
                json['currentLocation'] as Map<String, dynamic>)
            : null,
        rating: (json['rating'] ?? 0.0).toDouble(),
        totalRatings: json['totalRatings'] as int? ?? 0,
        completedTasks: json['completedTasks'] as int? ?? 0,
        serviceAreas:
            (json['serviceAreas'] as List<dynamic>?)?.cast<String>() ?? [],
      );
    } catch (e) {
      print('❌ Error parsing AgentModel for $agentId: $e');
      print('❌ JSON data: $json');
      rethrow;
    }
  }

  /// Converts AgentModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'verificationStatus': verificationStatus,
      'documents': documents.toJson(),
      'availability': availability,
      if (currentLocation != null) 'currentLocation': currentLocation!.toJson(),
      'rating': rating,
      'totalRatings': totalRatings,
      'completedTasks': completedTasks,
      'serviceAreas': serviceAreas,
    };
  }

  /// Creates a copy of this AgentModel with optional new values
  AgentModel copyWith({
    String? agentId,
    String? userId,
    String? verificationStatus,
    AgentDocuments? documents,
    bool? availability,
    LocationModel? currentLocation,
    double? rating,
    int? totalRatings,
    int? completedTasks,
    List<String>? serviceAreas,
  }) {
    return AgentModel(
      agentId: agentId ?? this.agentId,
      userId: userId ?? this.userId,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      documents: documents ?? this.documents,
      availability: availability ?? this.availability,
      currentLocation: currentLocation ?? this.currentLocation,
      rating: rating ?? this.rating,
      totalRatings: totalRatings ?? this.totalRatings,
      completedTasks: completedTasks ?? this.completedTasks,
      serviceAreas: serviceAreas ?? this.serviceAreas,
    );
  }

  /// Checks if agent is verified
  bool get isVerified => verificationStatus == 'approved';

  /// Checks if verification is pending
  bool get isPending => verificationStatus == 'pending';

  /// Checks if verification was rejected
  bool get isRejected => verificationStatus == 'rejected';

  /// Checks if agent is available
  bool get isAvailable => availability;

  /// Gets current latitude if location exists
  double? get currentLatitude => currentLocation?.latitude;

  /// Gets current longitude if location exists
  double? get currentLongitude => currentLocation?.longitude;

  @override
  List<Object?> get props => [
        agentId,
        userId,
        verificationStatus,
        documents,
        availability,
        currentLocation,
        rating,
        totalRatings,
        completedTasks,
        serviceAreas,
      ];

  @override
  String toString() {
    return 'AgentModel(agentId: $agentId, userId: $userId, status: $verificationStatus, available: $availability)';
  }
}

/// Agent verification documents
class AgentDocuments extends Equatable {
  final String? selfieUrl;
  final String ninNumber;
  final String? ninDocUrl;
  final String bankName;
  final String accountNumber;
  final String accountName;

  const AgentDocuments({
    this.selfieUrl,
    required this.ninNumber,
    this.ninDocUrl,
    required this.bankName,
    required this.accountNumber,
    required this.accountName,
  });

  /// Creates AgentDocuments from JSON
  factory AgentDocuments.fromJson(Map<String, dynamic> json) {
    return AgentDocuments(
      selfieUrl: json['selfieUrl'] as String?,
      ninNumber: json['ninNumber'] as String,
      ninDocUrl: json['ninDocUrl'] as String?,
      bankName: json['bankName'] as String,
      accountNumber: json['accountNumber'] as String,
      accountName: json['accountName'] as String,
    );
  }

  /// Converts AgentDocuments to JSON
  Map<String, dynamic> toJson() {
    return {
      if (selfieUrl != null) 'selfieUrl': selfieUrl,
      'ninNumber': ninNumber,
      if (ninDocUrl != null) 'ninDocUrl': ninDocUrl,
      'bankName': bankName,
      'accountNumber': accountNumber,
      'accountName': accountName,
    };
  }

  /// Creates a copy of this AgentDocuments with optional new values
  AgentDocuments copyWith({
    String? selfieUrl,
    String? ninNumber,
    String? ninDocUrl,
    String? bankName,
    String? accountNumber,
    String? accountName,
  }) {
    return AgentDocuments(
      selfieUrl: selfieUrl ?? this.selfieUrl,
      ninNumber: ninNumber ?? this.ninNumber,
      ninDocUrl: ninDocUrl ?? this.ninDocUrl,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      accountName: accountName ?? this.accountName,
    );
  }

  @override
  List<Object?> get props => [
        selfieUrl,
        ninNumber,
        ninDocUrl,
        bankName,
        accountNumber,
        accountName,
      ];
}
