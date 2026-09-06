import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../models/booking.dart';
import '../../models/review.dart';
import '../../providers/booking_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/review_service.dart';

class BookingTrackScreen extends ConsumerStatefulWidget {
  final String bookingId;
  const BookingTrackScreen({super.key, required this.bookingId});

  @override
  ConsumerState<BookingTrackScreen> createState() => _BookingTrackScreenState();
}

class _BookingTrackScreenState extends ConsumerState<BookingTrackScreen> {
  double _rating = 5.0;
  final TextEditingController _commentController = TextEditingController();
  bool _isSubmittingReview = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _showRatingDialog(Booking booking) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Center(child: Text('Rate your Sakhi')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('How was your experience with the service?', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.inkSoft)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    onPressed: () => setDialogState(() => _rating = index + 1.0),
                    icon: Icon(
                      index < _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: index < _rating ? Colors.orange : AppTheme.inkSoft,
                      size: 36,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _commentController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Add a comment (optional)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: AppTheme.surfaceFresh,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Maybe Later')),
            ElevatedButton(
              onPressed: _isSubmittingReview ? null : () async {
                setDialogState(() => _isSubmittingReview = true);
                final userProfile = ref.read(userProfileProvider).value;
                
                final review = Review(
                  bookingId: booking.id,
                  customerId: booking.customerId,
                  customerName: userProfile?.name ?? 'Customer',
                  maidId: booking.maidId,
                  rating: _rating,
                  comment: _commentController.text.trim(),
                  createdAt: DateTime.now(),
                );

                await ref.read(reviewServiceProvider).submitReview(review);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thank you for your feedback!')));
                }
              },
              child: _isSubmittingReview ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingAsync = ref.watch(singleBookingProvider(widget.bookingId));

    return Scaffold(
      appBar: AppBar(title: const Text('Track Booking')),
      body: bookingAsync.when(
        data: (booking) {
          // Logic to check if we should show rating
          final bool canRate = booking.status == BookingStatus.completed;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Maid Summary Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.borderDivider),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(radius: 24, backgroundColor: AppTheme.surfaceFresh, child: Icon(Icons.person)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(booking.requiredService, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text('Status: ${booking.status.name.replaceAll('_', ' ').toUpperCase()}', 
                                style: const TextStyle(fontSize: 12, color: AppTheme.primaryTeal, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                if (canRate) ...[
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryTint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Text('Service Completed!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(height: 8),
                        const Text('Please share your valuable feedback with us.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.inkSoft)),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _showRatingDialog(booking),
                          icon: const Icon(Icons.star_rate_rounded),
                          label: const Text('Rate & Review'),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 32),
                
                // Vertical Timeline
                _buildTimelineStep(context, 'Booking Requested', BookingStatus.requested, booking.status),
                _buildTimelineStep(context, 'Pending Confirmation', BookingStatus.pending_confirmation, booking.status),
                _buildTimelineStep(context, 'Confirmed', BookingStatus.confirmed, booking.status),
                _buildTimelineStep(context, 'Maid Assigned', BookingStatus.maid_assigned, booking.status),
                _buildTimelineStep(context, 'Maid On the Way', BookingStatus.maid_on_the_way, booking.status),
                _buildTimelineStep(context, 'Service Started', BookingStatus.service_started, booking.status),
                _buildTimelineStep(context, 'Completed', BookingStatus.completed, booking.status, isLast: true),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildTimelineStep(BuildContext context, String title, BookingStatus stepStatus, BookingStatus currentStatus, {bool isLast = false}) {
    bool isCompleted = currentStatus.index >= stepStatus.index;
    bool isCurrent = currentStatus == stepStatus;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted ? AppTheme.successGood : AppTheme.borderDivider,
                border: isCurrent ? Border.all(color: AppTheme.primaryClay, width: 2) : null,
              ),
              child: isCompleted ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isCompleted ? AppTheme.successGood : AppTheme.borderDivider,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                  color: isCompleted ? AppTheme.inkText : AppTheme.inkSoft,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }
}
