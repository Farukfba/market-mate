import '../models/analytics_model.dart';
import '../models/request_model.dart';
import '../models/payment_model.dart';
import '../models/rating_model.dart';
import '../models/user_model.dart';
import '../services/firebase_realtime_service.dart';

/// Repository for analytics and reporting
class AnalyticsRepository {
  final FirebaseRealtimeService _realtimeService;

  AnalyticsRepository(this._realtimeService);

  // ==================== Customer Analytics ====================

  /// Get customer analytics
  Future<CustomerAnalytics> getCustomerAnalytics(String customerId, {int days = 30}) async {
    try {
      final cutoffDate = DateTime.now().subtract(Duration(days: days)).millisecondsSinceEpoch;

      // Get all customer requests
      final requestsSnapshot = await _realtimeService.database
          .ref('requests')
          .orderByChild('customerId')
          .equalTo(customerId)
          .get();

      final requests = <RequestModel>[];
      if (requestsSnapshot.exists) {
        final data = requestsSnapshot.value as Map<Object?, Object?>;
        requests.addAll(
          data.entries.map((e) {
            final value = e.value as Map<Object?, Object?>;
            return RequestModel.fromJson(
              Map<String, dynamic>.from(value),
              e.key.toString(),
            );
          }),
        );
      }

      // Get all customer payments
      final paymentsSnapshot = await _realtimeService.database
          .ref('payments')
          .orderByChild('customerId')
          .equalTo(customerId)
          .get();

      final payments = <PaymentModel>[];
      if (paymentsSnapshot.exists) {
        final data = paymentsSnapshot.value as Map<Object?, Object?>;
        payments.addAll(
          data.entries.map((e) {
            final value = e.value as Map<Object?, Object?>;
            return PaymentModel.fromJson(
              Map<String, dynamic>.from(value),
              e.key.toString(),
            );
          }),
        );
      }

      // Get customer ratings (ratings given by customer to agents)
      final ratingsSnapshot = await _realtimeService.database
          .ref('ratings')
          .orderByChild('customerId')
          .equalTo(customerId)
          .get();

      final ratings = <RatingModel>[];
      if (ratingsSnapshot.exists) {
        final data = ratingsSnapshot.value as Map<Object?, Object?>;
        ratings.addAll(
          data.entries.map((e) {
            final value = e.value as Map<Object?, Object?>;
            return RatingModel.fromJson(
              Map<String, dynamic>.from(value),
              e.key.toString(),
            );
          }),
        );
      }

      // Calculate statistics
      final completedRequests = requests.where((r) => r.status == 'delivered').toList();
      final cancelledRequests = requests.where((r) => r.status == 'cancelled').toList();
      final completedPayments = payments.where((p) => p.status == PaymentStatus.completed).toList();

      final totalSpending = completedPayments.fold<double>(0, (sum, p) => sum + p.amount);
      final averageRequestValue = completedRequests.isNotEmpty ? totalSpending / completedRequests.length : 0.0;

      // Most used payment method
      final methodCounts = <String, int>{};
      for (final payment in completedPayments) {
        final method = payment.method.toString().split('.').last;
        methodCounts[method] = (methodCounts[method] ?? 0) + 1;
      }
      final mostUsedPaymentMethod = methodCounts.isEmpty
          ? 'N/A'
          : methodCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;

      // Favorite routes
      final routeCounts = <String, RouteFrequency>{};
      for (final request in completedRequests) {
        final key = '${request.pickupLocation.address}|${request.dropoffLocation.address}';
        if (routeCounts.containsKey(key)) {
          final existing = routeCounts[key]!;
          routeCounts[key] = RouteFrequency(
            pickupAddress: existing.pickupAddress,
            dropoffAddress: existing.dropoffAddress,
            count: existing.count + 1,
          );
        } else {
          routeCounts[key] = RouteFrequency(
            pickupAddress: request.pickupLocation.address ?? 'Unknown',
            dropoffAddress: request.dropoffLocation.address ?? 'Unknown',
            count: 1,
          );
        }
      }
      final favoriteRoutes = routeCounts.values.toList()..sort((a, b) => b.count.compareTo(a.count));

      // Spending trend
      final spendingByDate = <String, double>{};
      for (final payment in completedPayments) {
        if (payment.completedAt != null && payment.completedAt!.millisecondsSinceEpoch > cutoffDate) {
          final dateKey = _formatDate(payment.completedAt!);
          spendingByDate[dateKey] = (spendingByDate[dateKey] ?? 0) + payment.amount;
        }
      }
      final spendingTrend = spendingByDate.entries
          .map((e) => DailySpending(date: DateTime.parse(e.key), amount: e.value))
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      // Average rating given by customer
      final averageRating = ratings.isNotEmpty
          ? ratings.fold<double>(0, (sum, r) => sum + r.rating) / ratings.length
          : 0.0;

      // Last request date
      final sortedRequests = requests.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final lastRequestDate = sortedRequests.isNotEmpty 
          ? DateTime.fromMillisecondsSinceEpoch(sortedRequests.first.createdAt) 
          : null;

      return CustomerAnalytics(
        customerId: customerId,
        totalRequests: requests.length,
        completedRequests: completedRequests.length,
        cancelledRequests: cancelledRequests.length,
        totalSpending: totalSpending,
        averageRequestValue: averageRequestValue,
        mostUsedPaymentMethod: mostUsedPaymentMethod,
        favoriteRoutes: favoriteRoutes.take(5).toList(),
        spendingTrend: spendingTrend,
        lastRequestDate: lastRequestDate,
        averageRating: averageRating,
      );
    } catch (e) {
      throw Exception('Failed to get customer analytics: $e');
    }
  }

  // ==================== Agent Analytics ====================

  /// Get agent analytics
  Future<AgentAnalytics> getAgentAnalytics(String agentId, {int days = 30}) async {
    try {
      final cutoffDate = DateTime.now().subtract(Duration(days: days)).millisecondsSinceEpoch;

      // Get all agent tasks/requests
      final requestsSnapshot = await _realtimeService.database
          .ref('requests')
          .orderByChild('assignedAgentId')
          .equalTo(agentId)
          .get();

      final requests = <RequestModel>[];
      if (requestsSnapshot.exists) {
        final data = requestsSnapshot.value as Map<Object?, Object?>;
        requests.addAll(
          data.entries.map((e) {
            final value = e.value as Map<Object?, Object?>;
            return RequestModel.fromJson(
              Map<String, dynamic>.from(value),
              e.key.toString(),
            );
          }),
        );
      }

      // Get all agent payments
      final paymentsSnapshot = await _realtimeService.database
          .ref('payments')
          .orderByChild('agentId')
          .equalTo(agentId)
          .get();

      final payments = <PaymentModel>[];
      if (paymentsSnapshot.exists) {
        final data = paymentsSnapshot.value as Map<Object?, Object?>;
        payments.addAll(
          data.entries.map((e) {
            final value = e.value as Map<Object?, Object?>;
            return PaymentModel.fromJson(
              Map<String, dynamic>.from(value),
              e.key.toString(),
            );
          }),
        );
      }

      // Get agent ratings
      final ratingsSnapshot = await _realtimeService.database
          .ref('ratings')
          .orderByChild('agentId')
          .equalTo(agentId)
          .get();

      final ratings = <RatingModel>[];
      if (ratingsSnapshot.exists) {
        final data = ratingsSnapshot.value as Map<Object?, Object?>;
        ratings.addAll(
          data.entries.map((e) {
            final value = e.value as Map<Object?, Object?>;
            return RatingModel.fromJson(
              Map<String, dynamic>.from(value),
              e.key.toString(),
            );
          }),
        );
      }

      // Calculate statistics
      final completedDeliveries = requests.where((r) => r.status == 'delivered').toList();
      final cancelledDeliveries = requests.where((r) => r.status == 'cancelled').toList();
      final completedPayments = payments.where((p) => p.status == PaymentStatus.completed).toList();

      final totalEarnings = completedPayments.fold<double>(0, (sum, p) => sum + p.amount);
      final averageEarningsPerDelivery = completedDeliveries.isNotEmpty 
          ? totalEarnings / completedDeliveries.length 
          : 0.0;

      // Average rating
      final averageRating = ratings.isNotEmpty
          ? ratings.fold<double>(0, (sum, r) => sum + r.rating) / ratings.length
          : 0.0;

      // Acceptance and completion rates
      final assignedRequests = requests.where((r) => r.status != 'pending').toList();
      final acceptanceRate = requests.isNotEmpty 
          ? (assignedRequests.length / requests.length) * 100 
          : 0.0;
      final completionRate = assignedRequests.isNotEmpty 
          ? (completedDeliveries.length / assignedRequests.length) * 100 
          : 0.0;

      // Average delivery time (simplified - using 60 mins as estimate)
      final averageDeliveryTimeMinutes = completedDeliveries.isNotEmpty ? 60 : 0;

      // Earnings trend
      final earningsByDate = <String, DailyEarnings>{};
      for (final payment in completedPayments) {
        if (payment.completedAt != null && payment.completedAt!.millisecondsSinceEpoch > cutoffDate) {
          final dateKey = _formatDate(payment.completedAt!);
          final existing = earningsByDate[dateKey];
          if (existing != null) {
            earningsByDate[dateKey] = DailyEarnings(
              date: existing.date,
              amount: existing.amount + payment.amount,
              deliveries: existing.deliveries + 1,
            );
          } else {
            earningsByDate[dateKey] = DailyEarnings(
              date: DateTime.parse(dateKey),
              amount: payment.amount,
              deliveries: 1,
            );
          }
        }
      }
      final earningsTrend = earningsByDate.values.toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      // Peak hours analysis
      final hourlyStats = <int, HourlyPerformance>{};
      for (final request in completedDeliveries) {
        final hour = DateTime.fromMillisecondsSinceEpoch(request.createdAt).hour;
        final payment = payments.firstWhere(
          (p) => p.requestId == request.requestId,
          orElse: () => PaymentModel(
            paymentId: '',
            requestId: '',
            customerId: '',
            amount: 0,
            method: PaymentMethod.cashOnDelivery,
            status: PaymentStatus.pending,
            createdAt: DateTime.now(),
          ),
        );
        
        final existing = hourlyStats[hour];
        if (existing != null) {
          hourlyStats[hour] = HourlyPerformance(
            hour: hour,
            deliveries: existing.deliveries + 1,
            earnings: existing.earnings + payment.amount,
          );
        } else {
          hourlyStats[hour] = HourlyPerformance(
            hour: hour,
            deliveries: 1,
            earnings: payment.amount,
          );
        }
      }
      final peakHours = hourlyStats.values.toList()
        ..sort((a, b) => b.deliveries.compareTo(a.deliveries));

      // Last delivery date
      final sortedRequests = completedDeliveries.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final lastDeliveryDate = sortedRequests.isNotEmpty 
          ? DateTime.fromMillisecondsSinceEpoch(sortedRequests.first.createdAt)
          : null;

      return AgentAnalytics(
        agentId: agentId,
        totalDeliveries: requests.length,
        completedDeliveries: completedDeliveries.length,
        cancelledDeliveries: cancelledDeliveries.length,
        totalEarnings: totalEarnings,
        averageEarningsPerDelivery: averageEarningsPerDelivery,
        averageRating: averageRating,
        totalRatings: ratings.length,
        acceptanceRate: acceptanceRate,
        completionRate: completionRate,
        averageDeliveryTimeMinutes: averageDeliveryTimeMinutes,
        earningsTrend: earningsTrend,
        peakHours: peakHours.take(5).toList(),
        lastDeliveryDate: lastDeliveryDate,
        totalOnlineHours: 0, // TODO: Implement online time tracking
      );
    } catch (e) {
      throw Exception('Failed to get agent analytics: $e');
    }
  }

  // ==================== Admin Analytics ====================

  /// Get platform-wide analytics
  Future<AdminAnalytics> getAdminAnalytics({int days = 30}) async {
    try {
      final cutoffDate = DateTime.now().subtract(Duration(days: days)).millisecondsSinceEpoch;

      // Get all users
      final usersSnapshot = await _realtimeService.database.ref('users').get();
      final users = <UserModel>[];
      if (usersSnapshot.exists) {
        final data = usersSnapshot.value as Map<Object?, Object?>;
        users.addAll(
          data.entries.map((e) {
            final value = e.value as Map<Object?, Object?>;
            return UserModel.fromJson(
              Map<String, dynamic>.from(value),
              e.key.toString(),
            );
          }),
        );
      }

      final customers = users.where((u) => u.role == 'customer').toList();
      final agents = users.where((u) => u.role == 'agent').toList();

      // Get all requests
      final requestsSnapshot = await _realtimeService.database.ref('requests').get();
      final requests = <RequestModel>[];
      if (requestsSnapshot.exists) {
        final data = requestsSnapshot.value as Map<Object?, Object?>;
        requests.addAll(
          data.entries.map((e) {
            final value = e.value as Map<Object?, Object?>;
            return RequestModel.fromJson(
              Map<String, dynamic>.from(value),
              e.key.toString(),
            );
          }),
        );
      }

      // Get all payments
      final paymentsSnapshot = await _realtimeService.database.ref('payments').get();
      final payments = <PaymentModel>[];
      if (paymentsSnapshot.exists) {
        final data = paymentsSnapshot.value as Map<Object?, Object?>;
        payments.addAll(
          data.entries.map((e) {
            final value = e.value as Map<Object?, Object?>;
            return PaymentModel.fromJson(
              Map<String, dynamic>.from(value),
              e.key.toString(),
            );
          }),
        );
      }

      // Get all ratings
      final ratingsSnapshot = await _realtimeService.database.ref('ratings').get();
      final ratings = <RatingModel>[];
      if (ratingsSnapshot.exists) {
        final data = ratingsSnapshot.value as Map<Object?, Object?>;
        ratings.addAll(
          data.entries.map((e) {
            final value = e.value as Map<Object?, Object?>;
            return RatingModel.fromJson(
              Map<String, dynamic>.from(value),
              e.key.toString(),
            );
          }),
        );
      }

      // Calculate statistics
      final completedRequests = requests.where((r) => r.status == 'delivered').toList();
      final pendingRequests = requests.where((r) => r.status == 'pending' || r.status == 'accepted' || r.status == 'picked_up').toList();
      final cancelledRequests = requests.where((r) => r.status == 'cancelled').toList();

      final completedPayments = payments.where((p) => p.status == PaymentStatus.completed).toList();
      final totalRevenue = completedPayments.fold<double>(0, (sum, p) => sum + p.amount);
      final platformFee = totalRevenue * 0.10; // 10% platform fee

      // Active users (last X days)
      final activeCustomers = customers.where((c) {
        final userRequests = requests.where((r) => r.customerId == c.userId && r.createdAt > cutoffDate);
        return userRequests.isNotEmpty;
      }).length;

      final activeAgents = agents.where((a) {
        final agentRequests = requests.where((r) => r.assignedAgentId == a.userId && r.createdAt > cutoffDate);
        return agentRequests.isNotEmpty;
      }).length;

      // Online agents (estimate: 30% of active agents)
      final onlineAgents = (activeAgents * 0.3).toInt();

      // Revenue trend
      final revenueByDate = <String, DailyRevenue>{};
      for (final payment in completedPayments) {
        if (payment.completedAt != null && payment.completedAt!.millisecondsSinceEpoch > cutoffDate) {
          final dateKey = _formatDate(payment.completedAt!);
          final existing = revenueByDate[dateKey];
          if (existing != null) {
            revenueByDate[dateKey] = DailyRevenue(
              date: existing.date,
              revenue: existing.revenue + payment.amount,
              requests: existing.requests + 1,
            );
          } else {
            revenueByDate[dateKey] = DailyRevenue(
              date: DateTime.parse(dateKey),
              revenue: payment.amount,
              requests: 1,
            );
          }
        }
      }
      final revenueTrend = revenueByDate.values.toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      // Payment method breakdown
      final methodStats = <String, PaymentMethodStats>{};
      for (final payment in completedPayments) {
        final method = payment.method.toString().split('.').last;
        final existing = methodStats[method];
        if (existing != null) {
          methodStats[method] = PaymentMethodStats(
            method: method,
            count: existing.count + 1,
            totalAmount: existing.totalAmount + payment.amount,
          );
        } else {
          methodStats[method] = PaymentMethodStats(
            method: method,
            count: 1,
            totalAmount: payment.amount,
          );
        }
      }

      // Popular routes
      final routeStats = <String, PopularRoute>{};
      for (final request in completedRequests) {
        final key = '${request.pickupLocation.address}|${request.dropoffLocation.address}';
        final payment = payments.firstWhere(
          (p) => p.requestId == request.requestId,
          orElse: () => PaymentModel(
            paymentId: '',
            requestId: '',
            customerId: '',
            amount: 0,
            method: PaymentMethod.cashOnDelivery,
            status: PaymentStatus.pending,
            createdAt: DateTime.now(),
          ),
        );
        
        final existing = routeStats[key];
        if (existing != null) {
          routeStats[key] = PopularRoute(
            pickupAddress: existing.pickupAddress,
            dropoffAddress: existing.dropoffAddress,
            requestCount: existing.requestCount + 1,
            totalRevenue: existing.totalRevenue + payment.amount,
          );
        } else {
          routeStats[key] = PopularRoute(
            pickupAddress: request.pickupLocation.address ?? 'Unknown',
            dropoffAddress: request.dropoffLocation.address ?? 'Unknown',
            requestCount: 1,
            totalRevenue: payment.amount,
          );
        }
      }
      final popularRoutes = routeStats.values.toList()
        ..sort((a, b) => b.requestCount.compareTo(a.requestCount));

      // Top agents
      final agentStats = <String, TopAgent>{};
      for (final request in completedRequests) {
        if (request.assignedAgentId != null) {
          final agent = agents.firstWhere(
            (a) => a.userId == request.assignedAgentId,
            orElse: () => UserModel(
              userId: request.assignedAgentId!,
              email: '',
              name: 'Unknown',
              phone: '',
              role: 'agent',
              createdAt: DateTime.now().millisecondsSinceEpoch,
            ),
          );
          
          final payment = payments.firstWhere(
            (p) => p.requestId == request.requestId,
            orElse: () => PaymentModel(
              paymentId: '',
              requestId: '',
              customerId: '',
              amount: 0,
              method: PaymentMethod.cashOnDelivery,
              status: PaymentStatus.pending,
              createdAt: DateTime.now(),
            ),
          );

          final agentRatings = ratings.where((r) => r.agentId == request.assignedAgentId).toList();
          final avgRating = agentRatings.isNotEmpty
              ? agentRatings.fold<double>(0, (sum, r) => sum + r.rating) / agentRatings.length
              : 0.0;

          final existing = agentStats[request.assignedAgentId!];
          if (existing != null) {
            agentStats[request.assignedAgentId!] = TopAgent(
              agentId: existing.agentId,
              name: existing.name,
              deliveries: existing.deliveries + 1,
              earnings: existing.earnings + payment.amount,
              rating: avgRating,
            );
          } else {
            agentStats[request.assignedAgentId!] = TopAgent(
              agentId: request.assignedAgentId!,
              name: agent.name,
              deliveries: 1,
              earnings: payment.amount,
              rating: avgRating,
            );
          }
        }
      }
      final topAgents = agentStats.values.toList()
        ..sort((a, b) => b.deliveries.compareTo(a.deliveries));

      // Average delivery time (simplified)
      final averageDeliveryTime = completedRequests.isNotEmpty ? 60.0 : 0.0;

      // Customer satisfaction rate
      final satisfiedRatings = ratings.where((r) => r.rating >= 4).length;
      final customerSatisfactionRate = ratings.isNotEmpty 
          ? (satisfiedRatings / ratings.length) * 100 
          : 0.0;

      return AdminAnalytics(
        totalCustomers: customers.length,
        activeCustomers: activeCustomers,
        totalAgents: agents.length,
        activeAgents: activeAgents,
        onlineAgents: onlineAgents,
        totalRequests: requests.length,
        completedRequests: completedRequests.length,
        pendingRequests: pendingRequests.length,
        cancelledRequests: cancelledRequests.length,
        totalRevenue: totalRevenue,
        platformFee: platformFee,
        revenueTrend: revenueTrend,
        paymentMethodBreakdown: methodStats.values.toList(),
        popularRoutes: popularRoutes.take(10).toList(),
        topAgents: topAgents.take(10).toList(),
        averageDeliveryTime: averageDeliveryTime,
        customerSatisfactionRate: customerSatisfactionRate,
        calculatedAt: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to get admin analytics: $e');
    }
  }

  // ==================== Helper Methods ====================

  /// Format date as YYYY-MM-DD
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
