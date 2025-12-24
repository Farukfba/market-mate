import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/text_styles.dart';
import '../../data/service_locator.dart';

/// Debug utility screen to fix existing requests with temp-customer-id
class FixRequestsScreen extends StatefulWidget {
  const FixRequestsScreen({Key? key}) : super(key: key);

  @override
  State<FixRequestsScreen> createState() => _FixRequestsScreenState();
}

class _FixRequestsScreenState extends State<FixRequestsScreen> {
  bool _isFixing = false;
  String _status = '';
  List<String> _logs = [];

  Future<void> _fixRequests() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      setState(() {
        _status = 'Error: Not authenticated';
      });
      return;
    }

    setState(() {
      _isFixing = true;
      _status = 'Fixing requests...';
      _logs.clear();
    });

    try {
      final dbRef = ServiceLocator().realtimeService.database.ref('requests');
      final snapshot = await dbRef.get();

      if (!snapshot.exists) {
        setState(() {
          _status = 'No requests found';
          _isFixing = false;
        });
        return;
      }

      final allData = Map<String, dynamic>.from(snapshot.value as Map);
      int fixedCount = 0;

      for (var entry in allData.entries) {
        final key = entry.key;
        final data = Map<String, dynamic>.from(entry.value as Map);
        final customerId = data['customerId'];

        if (customerId == 'temp-customer-id') {
          // Update this request with the actual user ID
          await dbRef.child(key).update({
            'customerId': authState.user.userId,
          });

          fixedCount++;
          setState(() {
            _logs.add('✅ Fixed request $key');
          });
        } else {
          setState(() {
            _logs.add('⏭️ Skipped request $key (already has valid customerId)');
          });
        }
      }

      setState(() {
        _status = 'Done! Fixed $fixedCount requests';
        _isFixing = false;
      });
    } catch (e) {
      setState(() {
        _status = 'Error: $e';
        _isFixing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fix Requests'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fix Old Requests',
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'This will update all requests with "temp-customer-id" to use your actual user ID.',
                      style: AppTextStyles.body2.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isFixing ? null : _fixRequests,
                      child: _isFixing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Fix My Requests'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_status.isNotEmpty)
              Card(
                color: _status.startsWith('Error')
                    ? AppColors.error.withOpacity(0.1)
                    : AppColors.success.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    _status,
                    style: AppTextStyles.body1.copyWith(
                      color: _status.startsWith('Error')
                          ? AppColors.error
                          : AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            if (_logs.isNotEmpty) ...[
              Text(
                'Log:',
                style: AppTextStyles.h3,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Card(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _logs.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          _logs[index],
                          style: AppTextStyles.caption,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
