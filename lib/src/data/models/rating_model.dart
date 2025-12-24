import 'package:equatable/equatable.dart';

/// Rating model for task reviews
class RatingModel extends Equatable {
  final String ratingId;
  final String taskId;
  final String customerId;
  final String agentId;
  final double rating;
  final String? comment;
  final int createdAt;

  const RatingModel({
    required this.ratingId,
    required this.taskId,
    required this.customerId,
    required this.agentId,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  /// Creates a RatingModel from JSON
  factory RatingModel.fromJson(Map<String, dynamic> json, String ratingId) {
    return RatingModel(
      ratingId: ratingId,
      taskId: json['taskId'] as String,
      customerId: json['customerId'] as String,
      agentId: json['agentId'] as String,
      rating: (json['rating'] ?? 0.0).toDouble(),
      comment: json['comment'] as String?,
      createdAt: json['createdAt'] as int,
    );
  }

  /// Converts RatingModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'taskId': taskId,
      'customerId': customerId,
      'agentId': agentId,
      'rating': rating,
      if (comment != null && comment!.isNotEmpty) 'comment': comment,
      'createdAt': createdAt,
    };
  }

  /// Creates a copy of this RatingModel with optional new values
  RatingModel copyWith({
    String? ratingId,
    String? taskId,
    String? customerId,
    String? agentId,
    double? rating,
    String? comment,
    int? createdAt,
  }) {
    return RatingModel(
      ratingId: ratingId ?? this.ratingId,
      taskId: taskId ?? this.taskId,
      customerId: customerId ?? this.customerId,
      agentId: agentId ?? this.agentId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Checks if rating has a comment
  bool get hasComment => comment != null && comment!.isNotEmpty;

  /// Checks if rating is excellent (5 stars)
  bool get isExcellent => rating >= 5.0;

  /// Checks if rating is good (4+ stars)
  bool get isGood => rating >= 4.0;

  /// Checks if rating is average (3+ stars)
  bool get isAverage => rating >= 3.0;

  /// Checks if rating is poor (below 3 stars)
  bool get isPoor => rating < 3.0;

  @override
  List<Object?> get props => [
        ratingId,
        taskId,
        customerId,
        agentId,
        rating,
        comment,
        createdAt,
      ];

  @override
  String toString() {
    return 'RatingModel(ratingId: $ratingId, taskId: $taskId, agentId: $agentId, rating: $rating)';
  }
}
