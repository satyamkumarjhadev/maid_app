import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../models/booking.dart';
import 'earnings_screen.dart';

class MaidDashboardScreen extends ConsumerStatefulWidget {
  const MaidDashboardScreen({super.key});

  @override
  ConsumerState<MaidDashboardScreen> createState() => _MaidDashboardScreenState();
}

class _MaidDashboardScreenState extends ConsumerState<MaidDashboardScreen> {
  bool _isAvailable = true;

  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(userProfileProvider).value;
    final bookingsAsync = ref.watch(maidBookingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('SakhiCare Maid', style: Theme.of(context).textTheme.titleLarge),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => ref.read(authServiceProvider).signOut())],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Summary
            Row(
              children: [
                const CircleAvatar(radius: 30, backgroundColor: AppTheme.primaryTint, child: Icon(Icons.person, size: 30)),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(userProfile?.name ?? 'Maid Name', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const Text('Verified Sakhi', style: TextStyle(color: AppTheme.successGood, fontSize: 12)),
                  ],
                ),
                const Spacer(),
                Switch(value: _isAvailable, onChanged: (val) => setState(() => _isAvailable = val), activeColor: AppTheme.successGood),
              ],
            ),
            const SizedBox(height: 32),

            // Stats Row
            Row(
              children: [
                _MaidStatCard(label: 'Total Bookings', value: bookingsAsync.value?.length.toString() ?? '0', color: AppTheme.primaryTint),
                const SizedBox(width: 16),
                const _MaidStatCard(label: 'Rating', value: '4.9', color: AppTheme.goldTint),
              ],
            ),
            const SizedBox(height: 32),

            Text('Booking Requests', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            bookingsAsync.when(
              data: (bookings) => bookings.isEmpty
                  ? const Center(child: Text('No bookings yet.'))
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: bookings.length,
                      itemBuilder: (context, index) {
                        final booking = bookings[index];
                        return _BookingTile(
                          customer: 'Customer ID: ${booking.customerId.substring(0, 5)}',
                          time: booking.startTime,
                          service: booking.serviceCategory,
                          status: booking.status.name,
                          onAccept: booking.status == BookingStatus.requested
                              ? () => ref.read(bookingServiceProvider).updateBookingStatus(booking.id, BookingStatus.confirmed)
                              : null,
                          onReject: booking.status == BookingStatus.requested
                              ? () => ref.read(bookingServiceProvider).updateBookingStatus(booking.id, BookingStatus.cancelled)
                              : null,
                          onNextStep: () {
                            if (booking.status == BookingStatus.confirmed) {
                              ref.read(bookingServiceProvider).updateBookingStatus(booking.id, BookingStatus.maid_on_the_way);
                            } else if (booking.status == BookingStatus.maid_on_the_way) {
                              ref.read(bookingServiceProvider).updateBookingStatus(booking.id, BookingStatus.service_started);
                            } else if (booking.status == BookingStatus.service_started) {
                              ref.read(bookingServiceProvider).updateBookingStatus(booking.id, BookingStatus.completed);
                            }
                          },
                        );
                      },
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),

            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const MaidEarningsScreen()));
              },
              icon: const Icon(Icons.account_balance_wallet_outlined),
              label: const Text('View Earnings'),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.surfaceLinen2, foregroundColor: AppTheme.inkText),
            ),
          ],
        ),
      ),
    );
  }
}

class _MaidStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MaidStatCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
          ],
        ),
      ),
    );
  }
}

class _BookingTile extends StatelessWidget {
  final String customer;
  final String time;
  final String service;
  final String status;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onNextStep;

  const _BookingTile({
    required this.customer,
    required this.time,
    required this.service,
    required this.status,
    this.onAccept,
    this.onReject,
    this.onNextStep,
  });

  @override
  Widget build(BuildContext context) {
    String actionLabel = '';
    if (status == 'confirmed') actionLabel = 'Mark as On the Way';
    if (status == 'maid_on_the_way') actionLabel = 'Start Service';
    if (status == 'service_started') actionLabel = 'Mark as Completed';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderDivider),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(customer, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('$service • $time', style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: status == 'completed' ? AppTheme.successGood.withOpacity(0.1) : AppTheme.goldTint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status.replaceAll('_', ' ').toUpperCase(),
                  style: TextStyle(
                    fontSize: 9,
                    color: status == 'completed' ? AppTheme.successGood : AppTheme.goldRating,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (status == 'requested') ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(onPressed: onAccept, child: const Text('Accept')),
                ),
              ],
            ),
          ] else if (actionLabel.isNotEmpty) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onNextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryTint,
                foregroundColor: AppTheme.primaryClay,
              ),
              child: Text(actionLabel),
            ),
          ],
        ],
      ),
    );
  }
}
