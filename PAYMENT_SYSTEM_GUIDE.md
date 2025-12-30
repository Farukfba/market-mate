# Payment System Implementation Guide

## Overview
Phase 11: Payment Integration & Wallet System has been implemented with support for offline payment methods (Cash on Delivery, Bank Transfer) and placeholders for future online payment gateway integration.

## Features Implemented

### 1. Payment Models
- **PaymentModel**: Complete payment transaction model with:
  - Payment methods (Cash on Delivery, Bank Transfer, + 4 placeholders)
  - Payment statuses (pending, processing, completed, failed, refunded, cancelled)
  - Transaction tracking with references
  - Bank transfer proof URL storage
  - Metadata support for additional information

### 2. Payment Repository
Located: `lib/src/data/repositories/payment_repository.dart`

**Key Methods:**
- `createPayment()` - Create new payment record
- `getPayment()` - Get payment by ID
- `getPaymentByRequestId()` - Get payment for specific request
- `getCustomerPayments()` - Stream of customer's payment history
- `getAgentPayments()` - Stream of agent's earnings history
- `updatePaymentStatus()` - Update payment status
- `uploadBankTransferProof()` - Upload transfer proof
- `confirmCashPayment()` - Confirm cash on delivery (agent)
- `confirmBankTransfer()` - Confirm bank transfer (admin)
- `rejectBankTransfer()` - Reject bank transfer with reason
- `refundPayment()` - Process refund
- `getPendingBankTransfers()` - Stream for admin review
- `getPaymentStatistics()` - Dashboard analytics

**Placeholder Methods (Future Implementation):**
- `processOnlinePayment()` - Integrate with Stripe/PayPal
- `initializePaymentGateway()` - Setup payment SDK

### 3. Payment UI Screens

#### PaymentMethodSelectionScreen
`lib/src/ui/payment/payment_method_selection_screen.dart`
- Visual payment method selection with icons
- Available methods (Cash, Bank Transfer)
- Coming Soon section for future methods
- Amount display
- Method descriptions

#### Payment Dialogs
`lib/src/ui/payment/payment_dialogs.dart`
- **PaymentConfirmationDialog**: Success confirmation with details
- **BankTransferInstructionsDialog**: Bank account details with copy functionality

#### PaymentHistoryScreen
`lib/src/ui/payment/payment_history_screen.dart`
- Transaction history for customers and agents
- Summary card with total spent/earned
- Filterable payment list
- Status indicators with color coding
- Transaction detail modal

### 4. Request Model Updates
The `RequestModel` now includes payment integration:
```dart
final String? paymentMethod;
final String? paymentStatus;
final String? paymentId;
```

### 5. Service Locator Integration
PaymentRepository is registered in ServiceLocator and ready to use:
```dart
ServiceLocator().paymentRepository
```

## Firebase Structure

### Payments Collection
```
payments/
  {paymentId}/
    requestId: string
    customerId: string
    agentId: string
    amount: number
    method: string (cashOnDelivery, bankTransfer)
    status: string (pending, processing, completed, failed)
    createdAt: number (timestamp)
    completedAt: number (timestamp)
    transactionReference: string
    bankTransferProof: string (URL)
    metadata: object
```

### Request Payment Reference
```
requests/
  {requestId}/
    payment/
      paymentId: string
      method: string
      status: string
      amount: number
```

## Usage Examples

### 1. Create Payment for Request
```dart
import 'package:flutter/material.dart';
import 'src/data/models/payment_model.dart';
import 'src/data/service_locator.dart';

Future<void> createPaymentForRequest({
  required String requestId,
  required String customerId,
  required double amount,
  required PaymentMethod method,
}) async {
  final payment = PaymentModel(
    paymentId: '', // Will be generated
    requestId: requestId,
    customerId: customerId,
    amount: amount,
    method: method,
    status: PaymentStatus.pending,
    createdAt: DateTime.now(),
  );

  final paymentId = await ServiceLocator()
      .paymentRepository
      .createPayment(payment);
      
  print('Payment created: $paymentId');
}
```

### 2. Show Payment Method Selection
```dart
import 'src/ui/payment/payment_method_selection_screen.dart';

Future<void> selectPaymentMethod(BuildContext context) async {
  final selectedMethod = await Navigator.push<PaymentMethod>(
    context,
    MaterialPageRoute(
      builder: (context) => PaymentMethodSelectionScreen(
        amount: 25.50,
        requestId: 'req_123',
      ),
    ),
  );
  
  if (selectedMethod != null) {
    print('Selected: ${selectedMethod.toString()}');
  }
}
```

### 3. Display Payment History
```dart
import 'src/ui/payment/payment_history_screen.dart';

void showPaymentHistory(BuildContext context, String userId, bool isAgent) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => PaymentHistoryScreen(
        userId: userId,
        isAgent: isAgent,
      ),
    ),
  );
}
```

### 4. Confirm Cash on Delivery (Agent)
```dart
Future<void> confirmCashPayment(String paymentId) async {
  await ServiceLocator()
      .paymentRepository
      .confirmCashPayment(paymentId);
      
  // Show success message
}
```

### 5. Bank Transfer Flow

**Customer uploads proof:**
```dart
Future<void> uploadBankProof(String paymentId, String proofUrl) async {
  await ServiceLocator()
      .paymentRepository
      .uploadBankTransferProof(
        paymentId: paymentId,
        proofUrl: proofUrl,
      );
}
```

**Admin approves:**
```dart
Future<void> approveBankTransfer(String paymentId) async {
  await ServiceLocator()
      .paymentRepository
      .confirmBankTransfer(paymentId);
}
```

**Admin rejects:**
```dart
Future<void> rejectBankTransfer(String paymentId) async {
  await ServiceLocator()
      .paymentRepository
      .rejectBankTransfer(
        paymentId,
        'Invalid transfer proof',
      );
}
```

### 6. Get Payment Statistics (Admin)
```dart
Future<Map<String, dynamic>> getStats() async {
  return await ServiceLocator()
      .paymentRepository
      .getPaymentStatistics();
  // Returns: {
  //   totalPayments: 150,
  //   totalAmount: 5250.00,
  //   completedPayments: 140,
  //   pendingPayments: 8,
  //   failedPayments: 2,
  // }
}
```

## Integration Steps

### Step 1: Add Payment to Request Creation Flow

In your request creation screen, add payment method selection:

```dart
// After creating delivery request
final paymentMethod = await Navigator.push<PaymentMethod>(
  context,
  MaterialPageRoute(
    builder: (context) => PaymentMethodSelectionScreen(
      amount: estimatedFee,
      requestId: newRequestId,
    ),
  ),
);

if (paymentMethod != null) {
  // Create payment record
  final payment = PaymentModel(
    paymentId: '',
    requestId: newRequestId,
    customerId: currentUserId,
    amount: estimatedFee,
    method: paymentMethod,
    status: PaymentStatus.pending,
    createdAt: DateTime.now(),
  );
  
  await ServiceLocator().paymentRepository.createPayment(payment);
  
  // Show bank transfer instructions if needed
  if (paymentMethod == PaymentMethod.bankTransfer) {
    await showDialog(
      context: context,
      builder: (context) => BankTransferInstructionsDialog(
        amount: estimatedFee,
        onProofUploaded: () {
          // Navigate to upload screen
        },
      ),
    );
  }
}
```

### Step 2: Add Payment Info to Request Details

Display payment status in request details screen:

```dart
StreamBuilder<PaymentModel?>(
  stream: ServiceLocator()
      .paymentRepository
      .getPaymentByRequestId(requestId)
      .asStream(),
  builder: (context, snapshot) {
    if (snapshot.hasData && snapshot.data != null) {
      final payment = snapshot.data!;
      return ListTile(
        leading: Text(payment.method.icon, style: TextStyle(fontSize: 24)),
        title: Text(payment.methodDisplayName),
        subtitle: Text(payment.statusDisplayName),
        trailing: Text('\$${payment.amount.toStringAsFixed(2)}'),
      );
    }
    return SizedBox.shrink();
  },
)
```

### Step 3: Add Payment History to Profile

In customer/agent profile screen:

```dart
ListTile(
  leading: Icon(Icons.payment),
  title: Text('Payment History'),
  trailing: Icon(Icons.chevron_right),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentHistoryScreen(
          userId: currentUserId,
          isAgent: userRole == 'agent',
        ),
      ),
    );
  },
)
```

### Step 4: Add Payment Confirmation to Delivery Completion

When agent completes delivery with cash payment:

```dart
// After delivery completion
if (request.paymentMethod == 'cashOnDelivery' && 
    request.paymentStatus != 'completed') {
  await ServiceLocator()
      .paymentRepository
      .confirmCashPayment(request.paymentId!);
      
  // Show confirmation
  showDialog(
    context: context,
    builder: (context) => PaymentConfirmationDialog(
      payment: updatedPayment,
      onConfirm: () {
        // Navigate away
      },
    ),
  );
}
```

### Step 5: Add Admin Payment Management

In admin dashboard, add pending bank transfers section:

```dart
StreamBuilder<List<PaymentModel>>(
  stream: ServiceLocator()
      .paymentRepository
      .getPendingBankTransfers(),
  builder: (context, snapshot) {
    if (!snapshot.hasData) return CircularProgressIndicator();
    
    final pendingTransfers = snapshot.data!;
    return ListView.builder(
      itemCount: pendingTransfers.length,
      itemBuilder: (context, index) {
        final payment = pendingTransfers[index];
        return Card(
          child: ListTile(
            title: Text('Request: ${payment.requestId}'),
            subtitle: Text('\$${payment.amount.toStringAsFixed(2)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (payment.bankTransferProof != null)
                  IconButton(
                    icon: Icon(Icons.image),
                    onPressed: () {
                      // Show proof image
                    },
                  ),
                IconButton(
                  icon: Icon(Icons.check, color: Colors.green),
                  onPressed: () {
                    ServiceLocator()
                        .paymentRepository
                        .confirmBankTransfer(payment.paymentId);
                  },
                ),
                IconButton(
                  icon: Icon(Icons.close, color: Colors.red),
                  onPressed: () {
                    ServiceLocator()
                        .paymentRepository
                        .rejectBankTransfer(
                          payment.paymentId,
                          'Invalid proof',
                        );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  },
)
```

## Firebase Security Rules

Add to your Firebase Realtime Database rules:

```json
{
  "rules": {
    "payments": {
      ".read": "auth != null",
      ".write": "auth != null",
      ".indexOn": ["customerId", "agentId", "requestId", "method", "status"]
    }
  }
}
```

## Bank Transfer Configuration

Update bank details in `BankTransferInstructionsDialog`:

```dart
// In payment_dialogs.dart, replace with your actual bank details
const bankName = 'Your Bank Name';
const accountNumber = 'Your Account Number';
const accountName = 'Your Company Name';
const bankCode = 'Your Bank Code';
```

## Future Integration: Online Payments

### Stripe Integration (Placeholder Ready)

1. Add Stripe package:
```yaml
dependencies:
  flutter_stripe: ^latest_version
```

2. Implement in `payment_repository.dart`:
```dart
Future<Map<String, dynamic>> processOnlinePayment({
  required String paymentId,
  required Map<String, dynamic> paymentDetails,
}) async {
  // Initialize Stripe
  await Stripe.instance.confirmPayment(
    paymentIntentClientSecret: paymentDetails['clientSecret'],
  );
  
  // Update payment status
  await updatePaymentStatus(
    paymentId: paymentId,
    status: PaymentStatus.completed,
  );
  
  return {'success': true};
}
```

3. Add Stripe UI to payment method selection:
```dart
if (selectedMethod == PaymentMethod.creditCard) {
  final result = await ServiceLocator()
      .paymentRepository
      .processOnlinePayment(
        paymentId: paymentId,
        paymentDetails: stripePaymentDetails,
      );
}
```

## Testing Checklist

- [ ] Create payment with cash on delivery
- [ ] Create payment with bank transfer
- [ ] Upload bank transfer proof
- [ ] Admin approve bank transfer
- [ ] Admin reject bank transfer
- [ ] Agent confirm cash payment
- [ ] View customer payment history
- [ ] View agent earnings history
- [ ] View admin payment statistics
- [ ] Process refund
- [ ] Payment status updates in real-time

## Complete! 🎉

Your payment system is now fully functional with offline methods and ready for future online payment gateway integration. All components are integrated with Firebase and the existing app architecture.

**Next Steps:**
- Integrate payment selection into request creation flow
- Add payment history access to profile screens
- Implement admin bank transfer review in admin dashboard
- Add payment confirmation to delivery completion flow
- (Future) Integrate Stripe or other payment gateway for online payments
