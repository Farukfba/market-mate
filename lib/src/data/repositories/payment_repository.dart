import '../models/payment_model.dart';
import '../services/firebase_realtime_service.dart';

/// Repository for managing payment data
class PaymentRepository {
  final FirebaseRealtimeService _realtimeService;

  PaymentRepository(this._realtimeService);

  /// Creates a new payment record
  Future<String> createPayment(PaymentModel payment) async {
    try {
      final paymentId = _realtimeService.database
          .ref('payments')
          .push()
          .key;

      if (paymentId == null) {
        throw Exception('Failed to generate payment ID');
      }

      await _realtimeService.database
          .ref('payments/$paymentId')
          .set(payment.toJson());

      // Also create a reference under the request
      await _realtimeService.database
          .ref('requests/${payment.requestId}/payment')
          .set({
        'paymentId': paymentId,
        'method': payment.method.toString().split('.').last,
        'status': payment.status.toString().split('.').last,
        'amount': payment.amount,
      });

      return paymentId;
    } catch (e) {
      throw Exception('Failed to create payment: $e');
    }
  }

  /// Gets a payment by ID
  Future<PaymentModel?> getPayment(String paymentId) async {
    try {
      final snapshot = await _realtimeService.database
          .ref('payments/$paymentId')
          .get();

      if (!snapshot.exists) {
        return null;
      }

      return PaymentModel.fromJson(
        snapshot.value as Map<String, dynamic>,
        paymentId,
      );
    } catch (e) {
      throw Exception('Failed to get payment: $e');
    }
  }

  /// Gets payment for a specific request
  Future<PaymentModel?> getPaymentByRequestId(String requestId) async {
    try {
      final snapshot = await _realtimeService.database
          .ref('payments')
          .orderByChild('requestId')
          .equalTo(requestId)
          .limitToFirst(1)
          .get();

      if (!snapshot.exists) {
        return null;
      }

      final data = snapshot.value as Map<dynamic, dynamic>;
      final paymentId = data.keys.first as String;
      final paymentData = data[paymentId] as Map<String, dynamic>;

      return PaymentModel.fromJson(paymentData, paymentId);
    } catch (e) {
      throw Exception('Failed to get payment by request ID: $e');
    }
  }

  /// Gets all payments for a customer
  Stream<List<PaymentModel>> getCustomerPayments(String customerId) {
    return _realtimeService.database
        .ref('payments')
        .orderByChild('customerId')
        .equalTo(customerId)
        .onValue
        .map((event) {
      if (!event.snapshot.exists) {
        return <PaymentModel>[];
      }

      final data = event.snapshot.value as Map<dynamic, dynamic>;
      return data.entries.map((entry) {
        return PaymentModel.fromJson(
          Map<String, dynamic>.from(entry.value as Map),
          entry.key as String,
        );
      }).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  /// Gets all payments for an agent
  Stream<List<PaymentModel>> getAgentPayments(String agentId) {
    return _realtimeService.database
        .ref('payments')
        .orderByChild('agentId')
        .equalTo(agentId)
        .onValue
        .map((event) {
      if (!event.snapshot.exists) {
        return <PaymentModel>[];
      }

      final data = event.snapshot.value as Map<dynamic, dynamic>;
      return data.entries.map((entry) {
        return PaymentModel.fromJson(
          Map<String, dynamic>.from(entry.value as Map),
          entry.key as String,
        );
      }).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  /// Updates payment status
  Future<void> updatePaymentStatus({
    required String paymentId,
    required PaymentStatus status,
    String? transactionReference,
  }) async {
    try {
      final updates = <String, dynamic>{
        'status': status.toString().split('.').last,
      };

      if (status == PaymentStatus.completed) {
        updates['completedAt'] = DateTime.now().millisecondsSinceEpoch;
      }

      if (transactionReference != null) {
        updates['transactionReference'] = transactionReference;
      }

      await _realtimeService.database
          .ref('payments/$paymentId')
          .update(updates);

      // Also update the request payment status
      final payment = await getPayment(paymentId);
      if (payment != null) {
        await _realtimeService.database
            .ref('requests/${payment.requestId}/payment/status')
            .set(status.toString().split('.').last);
      }
    } catch (e) {
      throw Exception('Failed to update payment status: $e');
    }
  }

  /// Uploads bank transfer proof
  Future<void> uploadBankTransferProof({
    required String paymentId,
    required String proofUrl,
  }) async {
    try {
      await _realtimeService.database
          .ref('payments/$paymentId')
          .update({
        'bankTransferProof': proofUrl,
        'status': PaymentStatus.processing.toString().split('.').last,
      });

      // Update request payment status
      final payment = await getPayment(paymentId);
      if (payment != null) {
        await _realtimeService.database
            .ref('requests/${payment.requestId}/payment/status')
            .set(PaymentStatus.processing.toString().split('.').last);
      }
    } catch (e) {
      throw Exception('Failed to upload bank transfer proof: $e');
    }
  }

  /// Confirms cash on delivery payment (called by agent)
  Future<void> confirmCashPayment(String paymentId) async {
    try {
      await updatePaymentStatus(
        paymentId: paymentId,
        status: PaymentStatus.completed,
        transactionReference: 'CASH_${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      throw Exception('Failed to confirm cash payment: $e');
    }
  }

  /// Confirms bank transfer payment (called by admin after verification)
  Future<void> confirmBankTransfer(String paymentId) async {
    try {
      await updatePaymentStatus(
        paymentId: paymentId,
        status: PaymentStatus.completed,
      );
    } catch (e) {
      throw Exception('Failed to confirm bank transfer: $e');
    }
  }

  /// Rejects bank transfer payment
  Future<void> rejectBankTransfer(String paymentId, String reason) async {
    try {
      await _realtimeService.database
          .ref('payments/$paymentId')
          .update({
        'status': PaymentStatus.failed.toString().split('.').last,
        'metadata': {'rejectionReason': reason},
      });

      final payment = await getPayment(paymentId);
      if (payment != null) {
        await _realtimeService.database
            .ref('requests/${payment.requestId}/payment/status')
            .set(PaymentStatus.failed.toString().split('.').last);
      }
    } catch (e) {
      throw Exception('Failed to reject bank transfer: $e');
    }
  }

  /// Processes refund
  Future<void> refundPayment(String paymentId, String reason) async {
    try {
      await _realtimeService.database
          .ref('payments/$paymentId')
          .update({
        'status': PaymentStatus.refunded.toString().split('.').last,
        'metadata': {'refundReason': reason},
      });

      final payment = await getPayment(paymentId);
      if (payment != null) {
        await _realtimeService.database
            .ref('requests/${payment.requestId}/payment/status')
            .set(PaymentStatus.refunded.toString().split('.').last);
      }
    } catch (e) {
      throw Exception('Failed to process refund: $e');
    }
  }

  /// Gets pending bank transfer payments (for admin review)
  Stream<List<PaymentModel>> getPendingBankTransfers() {
    return _realtimeService.database
        .ref('payments')
        .orderByChild('method')
        .equalTo(PaymentMethod.bankTransfer.toString().split('.').last)
        .onValue
        .map((event) {
      if (!event.snapshot.exists) {
        return <PaymentModel>[];
      }

      final data = event.snapshot.value as Map<dynamic, dynamic>;
      return data.entries
          .map((entry) {
            return PaymentModel.fromJson(
              Map<String, dynamic>.from(entry.value as Map),
              entry.key as String,
            );
          })
          .where((payment) => payment.status == PaymentStatus.processing)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  /// Gets payment statistics for admin dashboard
  Future<Map<String, dynamic>> getPaymentStatistics() async {
    try {
      final snapshot = await _realtimeService.database
          .ref('payments')
          .get();

      if (!snapshot.exists) {
        return {
          'totalPayments': 0,
          'totalAmount': 0.0,
          'completedPayments': 0,
          'pendingPayments': 0,
          'failedPayments': 0,
        };
      }

      final data = snapshot.value as Map<dynamic, dynamic>;
      final payments = data.entries.map((entry) {
        return PaymentModel.fromJson(
          Map<String, dynamic>.from(entry.value as Map),
          entry.key as String,
        );
      }).toList();

      return {
        'totalPayments': payments.length,
        'totalAmount': payments
            .where((p) => p.status == PaymentStatus.completed)
            .fold(0.0, (sum, p) => sum + p.amount),
        'completedPayments': payments
            .where((p) => p.status == PaymentStatus.completed)
            .length,
        'pendingPayments': payments
            .where((p) => p.status == PaymentStatus.pending ||
                p.status == PaymentStatus.processing)
            .length,
        'failedPayments': payments
            .where((p) => p.status == PaymentStatus.failed)
            .length,
      };
    } catch (e) {
      throw Exception('Failed to get payment statistics: $e');
    }
  }

  /// PLACEHOLDER: Process online payment (future implementation)
  Future<Map<String, dynamic>> processOnlinePayment({
    required String paymentId,
    required Map<String, dynamic> paymentDetails,
  }) async {
    // TODO: Integrate with payment gateway (Stripe, PayPal, etc.)
    throw UnimplementedError(
      'Online payment processing not yet implemented. '
      'Integrate with payment gateway like Stripe or PayPal.',
    );
  }

  /// PLACEHOLDER: Initialize payment gateway (future implementation)
  Future<void> initializePaymentGateway() async {
    // TODO: Initialize Stripe/PayPal/other payment gateway SDK
    throw UnimplementedError(
      'Payment gateway initialization not yet implemented.',
    );
  }
}
