import 'package:equatable/equatable.dart';

/// Payment method types
enum PaymentMethod {
  cashOnDelivery,
  bankTransfer,
  // Placeholders for future integration
  creditCard,
  debitCard,
  mobileWallet,
  onlinePayment,
}

/// Payment status
enum PaymentStatus {
  pending,
  processing,
  completed,
  failed,
  refunded,
  cancelled,
}

/// Payment model representing a transaction
class PaymentModel extends Equatable {
  final String paymentId;
  final String requestId;
  final String customerId;
  final String? agentId;
  final double amount;
  final PaymentMethod method;
  final PaymentStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? transactionReference;
  final String? bankTransferProof; // URL to uploaded proof for bank transfers
  final Map<String, dynamic>? metadata;

  const PaymentModel({
    required this.paymentId,
    required this.requestId,
    required this.customerId,
    this.agentId,
    required this.amount,
    required this.method,
    required this.status,
    required this.createdAt,
    this.completedAt,
    this.transactionReference,
    this.bankTransferProof,
    this.metadata,
  });

  /// Creates a PaymentModel from JSON
  factory PaymentModel.fromJson(Map<String, dynamic> json, String paymentId) {
    return PaymentModel(
      paymentId: paymentId,
      requestId: json['requestId'] as String? ?? '',
      customerId: json['customerId'] as String? ?? '',
      agentId: json['agentId'] as String?,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      method: PaymentMethod.values.firstWhere(
        (m) => m.toString() == 'PaymentMethod.${json['method']}',
        orElse: () => PaymentMethod.cashOnDelivery,
      ),
      status: PaymentStatus.values.firstWhere(
        (s) => s.toString() == 'PaymentStatus.${json['status']}',
        orElse: () => PaymentStatus.pending,
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        json['createdAt'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      ),
      completedAt: json['completedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['completedAt'] as int)
          : null,
      transactionReference: json['transactionReference'] as String?,
      bankTransferProof: json['bankTransferProof'] as String?,
      metadata: json['metadata'] != null 
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : null,
    );
  }

  /// Converts PaymentModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'requestId': requestId,
      'customerId': customerId,
      if (agentId != null) 'agentId': agentId,
      'amount': amount,
      'method': method.toString().split('.').last,
      'status': status.toString().split('.').last,
      'createdAt': createdAt.millisecondsSinceEpoch,
      if (completedAt != null)
        'completedAt': completedAt!.millisecondsSinceEpoch,
      if (transactionReference != null)
        'transactionReference': transactionReference,
      if (bankTransferProof != null) 'bankTransferProof': bankTransferProof,
      if (metadata != null) 'metadata': metadata,
    };
  }

  /// Creates a copy with updated fields
  PaymentModel copyWith({
    String? paymentId,
    String? requestId,
    String? customerId,
    String? agentId,
    double? amount,
    PaymentMethod? method,
    PaymentStatus? status,
    DateTime? createdAt,
    DateTime? completedAt,
    String? transactionReference,
    String? bankTransferProof,
    Map<String, dynamic>? metadata,
  }) {
    return PaymentModel(
      paymentId: paymentId ?? this.paymentId,
      requestId: requestId ?? this.requestId,
      customerId: customerId ?? this.customerId,
      agentId: agentId ?? this.agentId,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      transactionReference: transactionReference ?? this.transactionReference,
      bankTransferProof: bankTransferProof ?? this.bankTransferProof,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Returns true if payment is offline (cash/bank transfer)
  bool get isOfflinePayment =>
      method == PaymentMethod.cashOnDelivery ||
      method == PaymentMethod.bankTransfer;

  /// Returns true if payment is online (future implementation)
  bool get isOnlinePayment => !isOfflinePayment;

  /// Returns a human-readable payment method name
  String get methodDisplayName {
    switch (method) {
      case PaymentMethod.cashOnDelivery:
        return 'Cash on Delivery';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
      case PaymentMethod.creditCard:
        return 'Credit Card';
      case PaymentMethod.debitCard:
        return 'Debit Card';
      case PaymentMethod.mobileWallet:
        return 'Mobile Wallet';
      case PaymentMethod.onlinePayment:
        return 'Online Payment';
    }
  }

  /// Returns a human-readable status name
  String get statusDisplayName {
    switch (status) {
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.processing:
        return 'Processing';
      case PaymentStatus.completed:
        return 'Completed';
      case PaymentStatus.failed:
        return 'Failed';
      case PaymentStatus.refunded:
        return 'Refunded';
      case PaymentStatus.cancelled:
        return 'Cancelled';
    }
  }

  @override
  List<Object?> get props => [
        paymentId,
        requestId,
        customerId,
        agentId,
        amount,
        method,
        status,
        createdAt,
        completedAt,
        transactionReference,
        bankTransferProof,
        metadata,
      ];
}

/// Extension to provide payment method descriptions
extension PaymentMethodExtension on PaymentMethod {
  String get description {
    switch (this) {
      case PaymentMethod.cashOnDelivery:
        return 'Pay with cash when the delivery is completed';
      case PaymentMethod.bankTransfer:
        return 'Transfer payment to bank account and upload proof';
      case PaymentMethod.creditCard:
        return 'Pay securely with your credit card (Coming soon)';
      case PaymentMethod.debitCard:
        return 'Pay securely with your debit card (Coming soon)';
      case PaymentMethod.mobileWallet:
        return 'Pay using mobile wallet services (Coming soon)';
      case PaymentMethod.onlinePayment:
        return 'Pay online securely (Coming soon)';
    }
  }

  bool get isAvailable {
    return this == PaymentMethod.cashOnDelivery ||
        this == PaymentMethod.bankTransfer;
  }

  String get icon {
    switch (this) {
      case PaymentMethod.cashOnDelivery:
        return '💵';
      case PaymentMethod.bankTransfer:
        return '🏦';
      case PaymentMethod.creditCard:
        return '💳';
      case PaymentMethod.debitCard:
        return '💳';
      case PaymentMethod.mobileWallet:
        return '📱';
      case PaymentMethod.onlinePayment:
        return '🌐';
    }
  }
}
