import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../models/booking.dart';
import '../../providers/booking_provider.dart';
import '../../providers/maid_provider.dart';
import '../../services/booking_service.dart';
import '../../widgets/reschedule_booking_dialog.dart';

class BookingDetailsScreen extends ConsumerWidget {
  final String bookingId;
  const BookingDetailsScreen({super.key, required this.bookingId});

  void _showCancelDialog(BuildContext context, WidgetRef ref) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(hintText: 'Reason for cancellation', border: OutlineInputBorder()),
          maxLines: 2,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Go Back')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              if (reasonController.text.isEmpty) return;
              await ref
                  .read(bookingServiceProvider)
                  .cancelBooking(
                    bookingId,
                    reason: reasonController.text,
                    charges: 50.0, // Simulated cancellation charge
                  );
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking Cancelled')));
              }
            },
            child: const Text('Confirm Cancellation'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingAsync = ref.watch(singleBookingProvider(bookingId));

    return Scaffold(
      backgroundColor: AppTheme.backgroundFresh,
      appBar: AppBar(title: const Text('Booking Details')),
      body: bookingAsync.when(
        data: (booking) {
          final maidAsync = ref.watch(singleMaidProvider(booking.maidId));

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.borderDivider),
                  ),
                  child: Row(
                    children: [
                      _StatusBadge(status: booking.status),
                      const Spacer(),
                      Text('ID: #${booking.id.substring(0, 8)}', style: const TextStyle(color: AppTheme.inkSoft, fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Maid Info
                maidAsync.when(
                  data: (maid) => Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundImage: maid?.photoUrl != null ? NetworkImage(maid!.photoUrl!) : null,
                          child: maid?.photoUrl == null ? const Icon(Icons.person) : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(maid?.name ?? 'Assigned Sakhi', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text(booking.serviceCategory, style: const TextStyle(color: AppTheme.inkSoft, fontSize: 13)),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.chat_bubble_outline, color: AppTheme.primaryTeal),
                        ),
                      ],
                    ),
                  ),
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => const Text('Error loading Sakhi details'),
                ),

                const SizedBox(height: 24),
                _SectionTitle('Service Schedule'),
                _InfoCard([
                  _DetailRow(label: 'Date', value: '${booking.date.day}/${booking.date.month}/${booking.date.year}'),
                  _DetailRow(label: 'Start Time', value: booking.startTime),
                  _DetailRow(label: 'Duration', value: '${booking.durationHours} Hours'),
                  if (booking.originalDate != null)
                    _DetailRow(
                      label: 'Original Date',
                      value: '${booking.originalDate!.day}/${booking.originalDate!.month}',
                      isWarning: true,
                    ),
                ]),

                const SizedBox(height: 24),
                _SectionTitle('Location'),
                _InfoCard([
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: AppTheme.primaryTeal, size: 20),
                      const SizedBox(width: 12),
                      Expanded(child: Text(booking.address, style: const TextStyle(fontSize: 14))),
                    ],
                  ),
                ]),

                const SizedBox(height: 24),
                _SectionTitle('Payment Breakdown'),
                _InfoCard([
                  _DetailRow(label: 'Service Charge', value: '₹${(booking.totalAmount - 50).toInt()}'),
                  _DetailRow(label: 'Platform Fee', value: '₹50'),
                  const Divider(),
                  _DetailRow(label: 'Total Amount', value: '₹${booking.totalAmount.toInt()}', isBold: true),
                  _DetailRow(label: 'Payment Method', value: booking.paymentMethod.toUpperCase()),
                  _DetailRow(
                    label: 'Payment Status',
                    value: booking.paymentStatus.toUpperCase(),
                    isSuccess: booking.paymentStatus == 'paid',
                  ),
                ]),

                if (booking.status == BookingStatus.cancelled) ...[
                  const SizedBox(height: 24),
                  _SectionTitle('Cancellation Details'),
                  _InfoCard([
                    _DetailRow(label: 'Reason', value: booking.cancellationReason ?? 'N/A'),
                    _DetailRow(label: 'Charges Deducted', value: '₹${booking.cancellationCharges?.toInt() ?? 0}', isWarning: true),
                    _DetailRow(label: 'Refund Processed', value: '₹${booking.refundAmount?.toInt() ?? 0}', isSuccess: true),
                  ]),
                ],

                const SizedBox(height: 40),

                // Actions
                if (booking.status == BookingStatus.requested || booking.status == BookingStatus.confirmed) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _showCancelDialog(context, ref),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                          child: const Text('Cancel Booking'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primaryTeal,
                            side: BorderSide(color: AppTheme.primaryTeal),
                          ),

                          onPressed: () => showDialog(
                            context: context,
                            builder: (context) =>
                                RescheduleBookingDialog(bookingId: bookingId, currentDate: booking.date, currentTime: booking.startTime),
                          ),
                          child: const Text('Reschedule'),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _SectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    );
  }

  Widget _InfoCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10)],
      ),
      child: Column(children: children),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final BookingStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color = AppTheme.primaryTeal;
    if (status == BookingStatus.cancelled) color = Colors.red;
    if (status == BookingStatus.completed) color = Colors.green;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(20)),
      child: Text(
        status.name.replaceAll('_', ' ').toUpperCase(),
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final bool isWarning;
  final bool isSuccess;

  const _DetailRow({required this.label, required this.value, this.isBold = false, this.isWarning = false, this.isSuccess = false});

  @override
  Widget build(BuildContext context) {
    Color valColor = AppTheme.inkText;
    if (isWarning) valColor = Colors.red;
    if (isSuccess) valColor = Colors.green;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.inkSoft, fontSize: 14)),
          Text(
            value,
            style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w600, fontSize: 14, color: valColor),
          ),
        ],
      ),
    );
  }
}
