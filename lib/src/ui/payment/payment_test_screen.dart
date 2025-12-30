import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/text_styles.dart';
import '../../data/models/payment_model.dart';
import '../../data/service_locator.dart';
import '../../blocs/auth/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'payment_method_selection_screen.dart';
import 'payment_history_screen.dart';
import 'payment_dialogs.dart';

/// Test screen for all payment features
class PaymentTestScreen extends StatefulWidget {
  const PaymentTestScreen({super.key});

  @override
  State<PaymentTestScreen> createState() => _PaymentTestScreenState();
}

class _PaymentTestScreenState extends State<PaymentTestScreen> {
  String? _selectedPaymentMethod;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final userId = authState is AuthAuthenticated ? authState.user.userId : '';
    final isAgent = authState is AuthAuthenticated ? authState.user.role == 'agent' : false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment System Test'),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Card(
            color: AppColors.primary.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.science, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Payment Features Testing',
                          style: AppTextStyles.headingMedium.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Test all payment system features',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Section 1: Payment Method Selection
          _buildSectionHeader('1. Payment Method Selection'),
          _buildTestButton(
            title: 'Select Payment Method',
            subtitle: 'Choose between Cash on Delivery or Bank Transfer',
            icon: Icons.payment,
            color: AppColors.primary,
            onPressed: () async {
              final method = await Navigator.push<PaymentMethod>(
                context,
                MaterialPageRoute(
                  builder: (context) => PaymentMethodSelectionScreen(
                    amount: 25.50,
                    requestId: 'test_request_123',
                  ),
                ),
              );
              if (method != null) {
                setState(() => _selectedPaymentMethod = method.toString().split('.').last);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Selected: ${method.toString().split('.').last}')),
                );
              }
            },
          ),
          if (_selectedPaymentMethod != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Selected: $_selectedPaymentMethod',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Section 2: Bank Transfer Instructions
          _buildSectionHeader('2. Bank Transfer Instructions'),
          _buildTestButton(
            title: 'View Bank Transfer Details',
            subtitle: 'See bank account info and copy details',
            icon: Icons.account_balance,
            color: Colors.blue,
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => BankTransferInstructionsDialog(
                  amount: 25.50,
                  onProofUploaded: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Proof upload would happen here')),
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Section 3: Payment History
          _buildSectionHeader('3. Payment History'),
          _buildTestButton(
            title: isAgent ? 'View Earnings History' : 'View Payment History',
            subtitle: 'See all past transactions',
            icon: Icons.history,
            color: Colors.purple,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PaymentHistoryScreen(
                    userId: userId,
                    isAgent: isAgent,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Section 4: Create Test Payment
          _buildSectionHeader('4. Create Test Payment'),
          _buildTestButton(
            title: 'Create Sample Payment (Cash)',
            subtitle: 'Add test payment to Firebase',
            icon: Icons.add_card,
            color: AppColors.success,
            isLoading: _isLoading,
            onPressed: () async {
              await _createTestPayment(
                userId: userId,
                method: PaymentMethod.cashOnDelivery,
              );
            },
          ),
          const SizedBox(height: 8),
          _buildTestButton(
            title: 'Create Sample Payment (Bank Transfer)',
            subtitle: 'Add pending bank transfer',
            icon: Icons.add_card,
            color: Colors.orange,
            isLoading: _isLoading,
            onPressed: () async {
              await _createTestPayment(
                userId: userId,
                method: PaymentMethod.bankTransfer,
              );
            },
          ),
          const SizedBox(height: 16),

          // Section 5: Payment Actions
          _buildSectionHeader('5. Payment Actions'),
          _buildTestButton(
            title: 'Confirm Cash Payment (Agent)',
            subtitle: 'Mark cash payment as completed',
            icon: Icons.check_circle,
            color: AppColors.success,
            onPressed: () async {
              // Get latest pending cash payment
              final payments = await ServiceLocator()
                  .paymentRepository
                  .getCustomerPayments(userId)
                  .first;
              
              final pendingCash = payments.firstWhere(
                (p) => p.method == PaymentMethod.cashOnDelivery && 
                       p.status == PaymentStatus.pending,
                orElse: () => throw 'No pending cash payment found',
              );

              await ServiceLocator()
                  .paymentRepository
                  .confirmCashPayment(pendingCash.paymentId);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cash payment confirmed!')),
              );
            },
          ),
          const SizedBox(height: 16),

          // Section 6: Payment Statistics
          _buildSectionHeader('6. Payment Statistics'),
          _buildTestButton(
            title: 'View Statistics',
            subtitle: 'Admin payment analytics',
            icon: Icons.analytics,
            color: Colors.indigo,
            onPressed: () async {
              setState(() => _isLoading = true);
              try {
                final stats = await ServiceLocator()
                    .paymentRepository
                    .getPaymentStatistics();
                
                setState(() => _isLoading = false);
                
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Payment Statistics'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Payments: ${stats['totalPayments']}'),
                        Text('Total Amount: \$${stats['totalAmount'].toStringAsFixed(2)}'),
                        Text('Completed: ${stats['completedPayments']}'),
                        Text('Pending: ${stats['pendingPayments']}'),
                        Text('Failed: ${stats['failedPayments']}'),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              } catch (e) {
                setState(() => _isLoading = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: AppTextStyles.bodyLarge.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildTestButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    bool isLoading = false,
  }) {
    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: AppTextStyles.bodySmall,
        ),
        trailing: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(Icons.chevron_right, color: color),
        onTap: isLoading ? null : onPressed,
      ),
    );
  }

  Future<void> _createTestPayment({
    required String userId,
    required PaymentMethod method,
  }) async {
    setState(() => _isLoading = true);
    try {
      final payment = PaymentModel(
        paymentId: '',
        requestId: 'test_request_${DateTime.now().millisecondsSinceEpoch}',
        customerId: userId,
        amount: 25.50,
        method: method,
        status: method == PaymentMethod.cashOnDelivery 
            ? PaymentStatus.pending 
            : PaymentStatus.processing,
        createdAt: DateTime.now(),
      );

      final paymentId = await ServiceLocator()
          .paymentRepository
          .createPayment(payment);

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment created: $paymentId'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}
