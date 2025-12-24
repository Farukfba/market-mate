import 'package:equatable/equatable.dart';

/// System-wide statistics model
class SystemStatsModel extends Equatable {
  final int totalUsers;
  final int totalCustomers;
  final int totalAgents;
  final int activeAgents;
  final int pendingAgents;
  final int verifiedAgents;
  final int totalRequests;
  final int pendingRequests;
  final int activeRequests;
  final int completedRequests;
  final int cancelledRequests;
  final double totalRevenue;
  final double todayRevenue;
  final int timestamp;

  const SystemStatsModel({
    required this.totalUsers,
    required this.totalCustomers,
    required this.totalAgents,
    required this.activeAgents,
    required this.pendingAgents,
    required this.verifiedAgents,
    required this.totalRequests,
    required this.pendingRequests,
    required this.activeRequests,
    required this.completedRequests,
    required this.cancelledRequests,
    required this.totalRevenue,
    required this.todayRevenue,
    required this.timestamp,
  });

  /// Creates SystemStatsModel from JSON
  factory SystemStatsModel.fromJson(Map<String, dynamic> json) {
    return SystemStatsModel(
      totalUsers: json['totalUsers'] as int? ?? 0,
      totalCustomers: json['totalCustomers'] as int? ?? 0,
      totalAgents: json['totalAgents'] as int? ?? 0,
      activeAgents: json['activeAgents'] as int? ?? 0,
      pendingAgents: json['pendingAgents'] as int? ?? 0,
      verifiedAgents: json['verifiedAgents'] as int? ?? 0,
      totalRequests: json['totalRequests'] as int? ?? 0,
      pendingRequests: json['pendingRequests'] as int? ?? 0,
      activeRequests: json['activeRequests'] as int? ?? 0,
      completedRequests: json['completedRequests'] as int? ?? 0,
      cancelledRequests: json['cancelledRequests'] as int? ?? 0,
      totalRevenue: (json['totalRevenue'] as num?)?.toDouble() ?? 0.0,
      todayRevenue: (json['todayRevenue'] as num?)?.toDouble() ?? 0.0,
      timestamp:
          json['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'totalUsers': totalUsers,
      'totalCustomers': totalCustomers,
      'totalAgents': totalAgents,
      'activeAgents': activeAgents,
      'pendingAgents': pendingAgents,
      'verifiedAgents': verifiedAgents,
      'totalRequests': totalRequests,
      'pendingRequests': pendingRequests,
      'activeRequests': activeRequests,
      'completedRequests': completedRequests,
      'cancelledRequests': cancelledRequests,
      'totalRevenue': totalRevenue,
      'todayRevenue': todayRevenue,
      'timestamp': timestamp,
    };
  }

  /// Get completion rate percentage
  double get completionRate {
    if (totalRequests == 0) return 0.0;
    return (completedRequests / totalRequests) * 100;
  }

  /// Get agent verification rate
  double get verificationRate {
    if (totalAgents == 0) return 0.0;
    return (verifiedAgents / totalAgents) * 100;
  }

  @override
  List<Object?> get props => [
        totalUsers,
        totalCustomers,
        totalAgents,
        activeAgents,
        pendingAgents,
        verifiedAgents,
        totalRequests,
        pendingRequests,
        activeRequests,
        completedRequests,
        cancelledRequests,
        totalRevenue,
        todayRevenue,
        timestamp,
      ];
}
