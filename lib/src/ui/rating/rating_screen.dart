import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/text_styles.dart';
import '../../data/models/request_model.dart';
import '../../data/models/rating_model.dart';
import '../../data/service_locator.dart';
import 'package:firebase_database/firebase_database.dart';

class RatingScreen extends StatefulWidget {
  final RequestModel request;
  final String customerId;

  const RatingScreen({
    Key? key,
    required this.request,
    required this.customerId,
  }) : super(key: key);

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  double _rating = 0;
  final TextEditingController _reviewController = TextEditingController();
  bool _isSubmitting = false;

  final List<String> _quickReviews = [
    'Great service!',
    'Very professional',
    'Fast delivery',
    'Handled with care',
    'Friendly agent',
    'On time',
  ];

  Future<void> _submitRating() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a rating'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final ratingsRef = FirebaseDatabase.instance.ref('ratings');
      final ratingRef = ratingsRef.push();

      final rating = RatingModel(
        ratingId: ratingRef.key!,
        taskId: widget.request.requestId,
        customerId: widget.customerId,
        agentId: widget.request.assignedAgentId!,
        rating: _rating,
        comment: _reviewController.text.trim(),
        createdAt: DateTime.now().millisecondsSinceEpoch,
      );

      await ratingRef.set(rating.toJson());

      // Update request with rating
      await FirebaseDatabase.instance
          .ref('requests/${widget.request.requestId}')
          .update({
        'rated': true,
        'rating': _rating,
      });

      // Send notification to agent about received rating
      try {
        await ServiceLocator()
            .notificationHelper
            .sendRatingReceivedNotification(
              agentId: widget.request.assignedAgentId!,
              rating: _rating,
              comment: _reviewController.text.trim(),
            );
      } catch (e) {
        print('🟡 Failed to send rating notification: $e');
        // Don't block rating submission if notification fails
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thank you for your feedback!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting rating: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rate Delivery'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            // Success Icon
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                size: 80,
                color: AppColors.success,
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Delivery Completed!',
              style: AppTextStyles.h2.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'How was your experience?',
              style: AppTextStyles.body1.copyWith(
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 32),

            // Star Rating
            Text(
              'Rate your agent',
              style: AppTextStyles.body1.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final starValue = index + 1.0;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _rating = starValue;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      _rating >= starValue ? Icons.star : Icons.star_border,
                      size: 48,
                      color: _rating >= starValue
                          ? Colors.amber
                          : AppColors.textSecondary,
                    ),
                  ),
                );
              }),
            ),

            if (_rating > 0) ...[
              const SizedBox(height: 8),
              Text(
                _getRatingText(_rating),
                style: AppTextStyles.body2.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Review Text Field
            Text(
              'Leave a review (optional)',
              style: AppTextStyles.body1.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: _reviewController,
              decoration: InputDecoration(
                hintText: 'Share your experience...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: AppColors.surface,
              ),
              maxLines: 4,
              maxLength: 500,
            ),

            const SizedBox(height: 16),

            // Quick Reviews
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: _quickReviews.map((review) {
                return ActionChip(
                  label: Text(review),
                  onPressed: () {
                    if (_reviewController.text.isEmpty) {
                      _reviewController.text = review;
                    } else if (!_reviewController.text.contains(review)) {
                      _reviewController.text += ', $review';
                    }
                  },
                  backgroundColor: AppColors.surface,
                  labelStyle: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 32),

            // Delivery Details Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Delivery Summary',
                    style: AppTextStyles.body1.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.inventory_2,
                    label: 'Item',
                    value: widget.request.itemDescription,
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.attach_money,
                    label: 'Delivery Fee',
                    value: '₦${widget.request.estimatedFee.toStringAsFixed(2)}',
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.payment,
                    label: 'Payment',
                    value: 'Cash on Delivery',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitRating,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: AppColors.primary,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Submit Rating',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 12),

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Skip for now'),
            ),
          ],
        ),
      ),
    );
  }

  String _getRatingText(double rating) {
    if (rating == 5) return 'Excellent!';
    if (rating == 4) return 'Very Good';
    if (rating == 3) return 'Good';
    if (rating == 2) return 'Fair';
    return 'Poor';
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: AppTextStyles.body2.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.body2.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
