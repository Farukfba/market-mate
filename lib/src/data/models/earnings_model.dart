import 'package:equatable/equatable.dart';

/// Earnings model for agent financial tracking
class EarningsModel extends Equatable {
  final String agentId;
  final double totalEarnings;
  final double pendingEarnings;
  final int completedTasks;
  final int lastUpdated;

  const EarningsModel({
    required this.agentId,
    required this.totalEarnings,
    required this.pendingEarnings,
    required this.completedTasks,
    required this.lastUpdated,
  });

  /// Creates an EarningsModel from JSON
  factory EarningsModel.fromJson(Map<String, dynamic> json, String agentId) {
    return EarningsModel(
      agentId: agentId,
      totalEarnings: (json['totalEarnings'] ?? 0.0).toDouble(),
      pendingEarnings: (json['pendingEarnings'] ?? 0.0).toDouble(),
      completedTasks: json['completedTasks'] as int? ?? 0,
      lastUpdated: json['lastUpdated'] as int,
    );
  }

  /// Converts EarningsModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'totalEarnings': totalEarnings,
      'pendingEarnings': pendingEarnings,
      'completedTasks': completedTasks,
      'lastUpdated': lastUpdated,
    };
  }

  /// Creates a copy of this EarningsModel with optional new values
  EarningsModel copyWith({
    String? agentId,
    double? totalEarnings,
    double? pendingEarnings,
    int? completedTasks,
    int? lastUpdated,
  }) {
    return EarningsModel(
      agentId: agentId ?? this.agentId,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      pendingEarnings: pendingEarnings ?? this.pendingEarnings,
      completedTasks: completedTasks ?? this.completedTasks,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  /// Gets available earnings (total - pending)
  double get availableEarnings => totalEarnings - pendingEarnings;

  /// Checks if there are pending earnings
  bool get hasPendingEarnings => pendingEarnings > 0;

  /// Gets average earnings per task
  double get averageEarningsPerTask {
    if (completedTasks == 0) return 0.0;
    return totalEarnings / completedTasks;
  }

  @override
  List<Object?> get props => [
        agentId,
        totalEarnings,
        pendingEarnings,
        completedTasks,
        lastUpdated,
      ];

  @override
  String toString() {
    return 'EarningsModel(agentId: $agentId, total: $totalEarnings, pending: $pendingEarnings, tasks: $completedTasks)';
  }
}
