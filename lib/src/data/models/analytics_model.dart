import 'package:equatable/equatable.dart';

/// Customer analytics data
class CustomerAnalytics extends Equatable {
  final String customerId;
  final int totalRequests;
  final int completedRequests;
  final int cancelledRequests;
  final double totalSpending;
  final double averageRequestValue;
  final String mostUsedPaymentMethod;
  final List<RouteFrequency> favoriteRoutes;
  final List<DailySpending> spendingTrend;
  final DateTime? lastRequestDate;
  final double averageRating; // Rating given to agents

  const CustomerAnalytics({
    required this.customerId,
    required this.totalRequests,
    required this.completedRequests,
    required this.cancelledRequests,
    required this.totalSpending,
    required this.averageRequestValue,
    required this.mostUsedPaymentMethod,
    required this.favoriteRoutes,
    required this.spendingTrend,
    this.lastRequestDate,
    required this.averageRating,
  });

  factory CustomerAnalytics.fromJson(Map<String, dynamic> json) {
    return CustomerAnalytics(
      customerId: json['customerId'] as String,
      totalRequests: json['totalRequests'] as int? ?? 0,
      completedRequests: json['completedRequests'] as int? ?? 0,
      cancelledRequests: json['cancelledRequests'] as int? ?? 0,
      totalSpending: (json['totalSpending'] as num?)?.toDouble() ?? 0.0,
      averageRequestValue: (json['averageRequestValue'] as num?)?.toDouble() ?? 0.0,
      mostUsedPaymentMethod: json['mostUsedPaymentMethod'] as String? ?? 'N/A',
      favoriteRoutes: (json['favoriteRoutes'] as List<dynamic>?)
              ?.map((e) => RouteFrequency.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      spendingTrend: (json['spendingTrend'] as List<dynamic>?)
              ?.map((e) => DailySpending.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      lastRequestDate: json['lastRequestDate'] != null
          ? DateTime.parse(json['lastRequestDate'] as String)
          : null,
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'totalRequests': totalRequests,
      'completedRequests': completedRequests,
      'cancelledRequests': cancelledRequests,
      'totalSpending': totalSpending,
      'averageRequestValue': averageRequestValue,
      'mostUsedPaymentMethod': mostUsedPaymentMethod,
      'favoriteRoutes': favoriteRoutes.map((e) => e.toJson()).toList(),
      'spendingTrend': spendingTrend.map((e) => e.toJson()).toList(),
      'lastRequestDate': lastRequestDate?.toIso8601String(),
      'averageRating': averageRating,
    };
  }

  @override
  List<Object?> get props => [
        customerId,
        totalRequests,
        completedRequests,
        cancelledRequests,
        totalSpending,
        averageRequestValue,
        mostUsedPaymentMethod,
        favoriteRoutes,
        spendingTrend,
        lastRequestDate,
        averageRating,
      ];
}

/// Agent analytics data
class AgentAnalytics extends Equatable {
  final String agentId;
  final int totalDeliveries;
  final int completedDeliveries;
  final int cancelledDeliveries;
  final double totalEarnings;
  final double averageEarningsPerDelivery;
  final double averageRating;
  final int totalRatings;
  final double acceptanceRate; // % of assigned tasks accepted
  final double completionRate; // % of accepted tasks completed
  final int averageDeliveryTimeMinutes;
  final List<DailyEarnings> earningsTrend;
  final List<HourlyPerformance> peakHours;
  final DateTime? lastDeliveryDate;
  final int totalOnlineHours;

  const AgentAnalytics({
    required this.agentId,
    required this.totalDeliveries,
    required this.completedDeliveries,
    required this.cancelledDeliveries,
    required this.totalEarnings,
    required this.averageEarningsPerDelivery,
    required this.averageRating,
    required this.totalRatings,
    required this.acceptanceRate,
    required this.completionRate,
    required this.averageDeliveryTimeMinutes,
    required this.earningsTrend,
    required this.peakHours,
    this.lastDeliveryDate,
    required this.totalOnlineHours,
  });

  factory AgentAnalytics.fromJson(Map<String, dynamic> json) {
    return AgentAnalytics(
      agentId: json['agentId'] as String,
      totalDeliveries: json['totalDeliveries'] as int? ?? 0,
      completedDeliveries: json['completedDeliveries'] as int? ?? 0,
      cancelledDeliveries: json['cancelledDeliveries'] as int? ?? 0,
      totalEarnings: (json['totalEarnings'] as num?)?.toDouble() ?? 0.0,
      averageEarningsPerDelivery: (json['averageEarningsPerDelivery'] as num?)?.toDouble() ?? 0.0,
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
      totalRatings: json['totalRatings'] as int? ?? 0,
      acceptanceRate: (json['acceptanceRate'] as num?)?.toDouble() ?? 0.0,
      completionRate: (json['completionRate'] as num?)?.toDouble() ?? 0.0,
      averageDeliveryTimeMinutes: json['averageDeliveryTimeMinutes'] as int? ?? 0,
      earningsTrend: (json['earningsTrend'] as List<dynamic>?)
              ?.map((e) => DailyEarnings.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      peakHours: (json['peakHours'] as List<dynamic>?)
              ?.map((e) => HourlyPerformance.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      lastDeliveryDate: json['lastDeliveryDate'] != null
          ? DateTime.parse(json['lastDeliveryDate'] as String)
          : null,
      totalOnlineHours: json['totalOnlineHours'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'agentId': agentId,
      'totalDeliveries': totalDeliveries,
      'completedDeliveries': completedDeliveries,
      'cancelledDeliveries': cancelledDeliveries,
      'totalEarnings': totalEarnings,
      'averageEarningsPerDelivery': averageEarningsPerDelivery,
      'averageRating': averageRating,
      'totalRatings': totalRatings,
      'acceptanceRate': acceptanceRate,
      'completionRate': completionRate,
      'averageDeliveryTimeMinutes': averageDeliveryTimeMinutes,
      'earningsTrend': earningsTrend.map((e) => e.toJson()).toList(),
      'peakHours': peakHours.map((e) => e.toJson()).toList(),
      'lastDeliveryDate': lastDeliveryDate?.toIso8601String(),
      'totalOnlineHours': totalOnlineHours,
    };
  }

  @override
  List<Object?> get props => [
        agentId,
        totalDeliveries,
        completedDeliveries,
        cancelledDeliveries,
        totalEarnings,
        averageEarningsPerDelivery,
        averageRating,
        totalRatings,
        acceptanceRate,
        completionRate,
        averageDeliveryTimeMinutes,
        earningsTrend,
        peakHours,
        lastDeliveryDate,
        totalOnlineHours,
      ];
}

/// Admin platform analytics
class AdminAnalytics extends Equatable {
  final int totalCustomers;
  final int activeCustomers; // Active in last 30 days
  final int totalAgents;
  final int activeAgents;
  final int onlineAgents;
  final int totalRequests;
  final int completedRequests;
  final int pendingRequests;
  final int cancelledRequests;
  final double totalRevenue;
  final double platformFee; // 10% of total revenue
  final List<DailyRevenue> revenueTrend;
  final List<PaymentMethodStats> paymentMethodBreakdown;
  final List<PopularRoute> popularRoutes;
  final List<TopAgent> topAgents;
  final double averageDeliveryTime;
  final double customerSatisfactionRate;
  final DateTime calculatedAt;

  const AdminAnalytics({
    required this.totalCustomers,
    required this.activeCustomers,
    required this.totalAgents,
    required this.activeAgents,
    required this.onlineAgents,
    required this.totalRequests,
    required this.completedRequests,
    required this.pendingRequests,
    required this.cancelledRequests,
    required this.totalRevenue,
    required this.platformFee,
    required this.revenueTrend,
    required this.paymentMethodBreakdown,
    required this.popularRoutes,
    required this.topAgents,
    required this.averageDeliveryTime,
    required this.customerSatisfactionRate,
    required this.calculatedAt,
  });

  factory AdminAnalytics.fromJson(Map<String, dynamic> json) {
    return AdminAnalytics(
      totalCustomers: json['totalCustomers'] as int? ?? 0,
      activeCustomers: json['activeCustomers'] as int? ?? 0,
      totalAgents: json['totalAgents'] as int? ?? 0,
      activeAgents: json['activeAgents'] as int? ?? 0,
      onlineAgents: json['onlineAgents'] as int? ?? 0,
      totalRequests: json['totalRequests'] as int? ?? 0,
      completedRequests: json['completedRequests'] as int? ?? 0,
      pendingRequests: json['pendingRequests'] as int? ?? 0,
      cancelledRequests: json['cancelledRequests'] as int? ?? 0,
      totalRevenue: (json['totalRevenue'] as num?)?.toDouble() ?? 0.0,
      platformFee: (json['platformFee'] as num?)?.toDouble() ?? 0.0,
      revenueTrend: (json['revenueTrend'] as List<dynamic>?)
              ?.map((e) => DailyRevenue.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      paymentMethodBreakdown: (json['paymentMethodBreakdown'] as List<dynamic>?)
              ?.map((e) => PaymentMethodStats.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      popularRoutes: (json['popularRoutes'] as List<dynamic>?)
              ?.map((e) => PopularRoute.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      topAgents: (json['topAgents'] as List<dynamic>?)
              ?.map((e) => TopAgent.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      averageDeliveryTime: (json['averageDeliveryTime'] as num?)?.toDouble() ?? 0.0,
      customerSatisfactionRate: (json['customerSatisfactionRate'] as num?)?.toDouble() ?? 0.0,
      calculatedAt: DateTime.parse(json['calculatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalCustomers': totalCustomers,
      'activeCustomers': activeCustomers,
      'totalAgents': totalAgents,
      'activeAgents': activeAgents,
      'onlineAgents': onlineAgents,
      'totalRequests': totalRequests,
      'completedRequests': completedRequests,
      'pendingRequests': pendingRequests,
      'cancelledRequests': cancelledRequests,
      'totalRevenue': totalRevenue,
      'platformFee': platformFee,
      'revenueTrend': revenueTrend.map((e) => e.toJson()).toList(),
      'paymentMethodBreakdown': paymentMethodBreakdown.map((e) => e.toJson()).toList(),
      'popularRoutes': popularRoutes.map((e) => e.toJson()).toList(),
      'topAgents': topAgents.map((e) => e.toJson()).toList(),
      'averageDeliveryTime': averageDeliveryTime,
      'customerSatisfactionRate': customerSatisfactionRate,
      'calculatedAt': calculatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        totalCustomers,
        activeCustomers,
        totalAgents,
        activeAgents,
        onlineAgents,
        totalRequests,
        completedRequests,
        pendingRequests,
        cancelledRequests,
        totalRevenue,
        platformFee,
        revenueTrend,
        paymentMethodBreakdown,
        popularRoutes,
        topAgents,
        averageDeliveryTime,
        customerSatisfactionRate,
        calculatedAt,
      ];
}

// Supporting models

class RouteFrequency extends Equatable {
  final String pickupAddress;
  final String dropoffAddress;
  final int count;

  const RouteFrequency({
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.count,
  });

  factory RouteFrequency.fromJson(Map<String, dynamic> json) {
    return RouteFrequency(
      pickupAddress: json['pickupAddress'] as String,
      dropoffAddress: json['dropoffAddress'] as String,
      count: json['count'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pickupAddress': pickupAddress,
      'dropoffAddress': dropoffAddress,
      'count': count,
    };
  }

  @override
  List<Object?> get props => [pickupAddress, dropoffAddress, count];
}

class DailySpending extends Equatable {
  final DateTime date;
  final double amount;

  const DailySpending({
    required this.date,
    required this.amount,
  });

  factory DailySpending.fromJson(Map<String, dynamic> json) {
    return DailySpending(
      date: DateTime.parse(json['date'] as String),
      amount: (json['amount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'amount': amount,
    };
  }

  @override
  List<Object?> get props => [date, amount];
}

class DailyEarnings extends Equatable {
  final DateTime date;
  final double amount;
  final int deliveries;

  const DailyEarnings({
    required this.date,
    required this.amount,
    required this.deliveries,
  });

  factory DailyEarnings.fromJson(Map<String, dynamic> json) {
    return DailyEarnings(
      date: DateTime.parse(json['date'] as String),
      amount: (json['amount'] as num).toDouble(),
      deliveries: json['deliveries'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'amount': amount,
      'deliveries': deliveries,
    };
  }

  @override
  List<Object?> get props => [date, amount, deliveries];
}

class HourlyPerformance extends Equatable {
  final int hour; // 0-23
  final int deliveries;
  final double earnings;

  const HourlyPerformance({
    required this.hour,
    required this.deliveries,
    required this.earnings,
  });

  factory HourlyPerformance.fromJson(Map<String, dynamic> json) {
    return HourlyPerformance(
      hour: json['hour'] as int,
      deliveries: json['deliveries'] as int,
      earnings: (json['earnings'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hour': hour,
      'deliveries': deliveries,
      'earnings': earnings,
    };
  }

  @override
  List<Object?> get props => [hour, deliveries, earnings];
}

class DailyRevenue extends Equatable {
  final DateTime date;
  final double revenue;
  final int requests;

  const DailyRevenue({
    required this.date,
    required this.revenue,
    required this.requests,
  });

  factory DailyRevenue.fromJson(Map<String, dynamic> json) {
    return DailyRevenue(
      date: DateTime.parse(json['date'] as String),
      revenue: (json['revenue'] as num).toDouble(),
      requests: json['requests'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'revenue': revenue,
      'requests': requests,
    };
  }

  @override
  List<Object?> get props => [date, revenue, requests];
}

class PaymentMethodStats extends Equatable {
  final String method;
  final int count;
  final double totalAmount;

  const PaymentMethodStats({
    required this.method,
    required this.count,
    required this.totalAmount,
  });

  factory PaymentMethodStats.fromJson(Map<String, dynamic> json) {
    return PaymentMethodStats(
      method: json['method'] as String,
      count: json['count'] as int,
      totalAmount: (json['totalAmount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'method': method,
      'count': count,
      'totalAmount': totalAmount,
    };
  }

  @override
  List<Object?> get props => [method, count, totalAmount];
}

class PopularRoute extends Equatable {
  final String pickupAddress;
  final String dropoffAddress;
  final int requestCount;
  final double totalRevenue;

  const PopularRoute({
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.requestCount,
    required this.totalRevenue,
  });

  factory PopularRoute.fromJson(Map<String, dynamic> json) {
    return PopularRoute(
      pickupAddress: json['pickupAddress'] as String,
      dropoffAddress: json['dropoffAddress'] as String,
      requestCount: json['requestCount'] as int,
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pickupAddress': pickupAddress,
      'dropoffAddress': dropoffAddress,
      'requestCount': requestCount,
      'totalRevenue': totalRevenue,
    };
  }

  @override
  List<Object?> get props => [pickupAddress, dropoffAddress, requestCount, totalRevenue];
}

class TopAgent extends Equatable {
  final String agentId;
  final String name;
  final int deliveries;
  final double earnings;
  final double rating;

  const TopAgent({
    required this.agentId,
    required this.name,
    required this.deliveries,
    required this.earnings,
    required this.rating,
  });

  factory TopAgent.fromJson(Map<String, dynamic> json) {
    return TopAgent(
      agentId: json['agentId'] as String,
      name: json['name'] as String,
      deliveries: json['deliveries'] as int,
      earnings: (json['earnings'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'agentId': agentId,
      'name': name,
      'deliveries': deliveries,
      'earnings': earnings,
      'rating': rating,
    };
  }

  @override
  List<Object?> get props => [agentId, name, deliveries, earnings, rating];
}
