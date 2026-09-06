import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../models/booking.dart';
import '../../providers/booking_provider.dart';
import '../../services/booking_service.dart';

class MaidBookingsListScreen extends ConsumerWidget {
  const MaidBookingsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(maidBookingsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('All Bookings'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Active'),
              Tab(text: 'Past'),
            ],
            indicatorColor: AppTheme.primaryTeal,
            labelColor: AppTheme.primaryTeal,
          ),
        ),
        body: bookingsAsync.when(
          data: (bookings) {
            final active = bookings.where((b) => 
              b.status != BookingStatus.completed && 
              b.status != BookingStatus.cancelled
            ).toList();
            
            final past = bookings.where((b) => 
              b.status == BookingStatus.completed || 
              b.status == BookingStatus.cancelled
            ).toList();

            return TabBarView(
              children: [
                _BookingListView(bookings: active, emptyMessage: 'No active bookings'),
                _BookingListView(bookings: past, emptyMessage: 'No previous bookings'),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }
}

class _BookingListView extends ConsumerWidget {
  final List<Booking> bookings;
  final String emptyMessage;

  const _BookingListView({required this.bookings, required this.emptyMessage});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (bookings.isEmpty) {
      return Center(child: Text(emptyMessage, style: const TextStyle(color: AppTheme.inkSoft)));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: bookings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return _BookingTile(booking: booking);
      },
    );
  }
}

class _BookingTile extends ConsumerWidget {
  final Booking booking;
  const _BookingTile({required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isCompleted = booking.status == BookingStatus.completed;
    bool isCancelled = booking.status == BookingStatus.cancelled;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderDivider),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (isCompleted ? Colors.green : (isCancelled ? Colors.red : AppTheme.primaryTeal)).withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCompleted ? Icons.check : (isCancelled ? Icons.close : Icons.calendar_month),
                  color: isCompleted ? Colors.green : (isCancelled ? Colors.red : AppTheme.primaryTeal),
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.requiredService, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('${booking.date.day}/${booking.date.month} • ${booking.startTime}', style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
                  ],
                ),
              ),
              Text(
                '₹${booking.totalAmount.toInt()}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryTeal),
              ),
            ],
          ),
          if (!isCompleted && !isCancelled) ...[
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.inkSoft),
                const SizedBox(width: 6),
                Expanded(child: Text(booking.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
