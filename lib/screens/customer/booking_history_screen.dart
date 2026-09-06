import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../models/booking.dart';
import '../../providers/booking_provider.dart';
import 'booking_details_screen.dart';

class BookingHistoryScreen extends ConsumerWidget {
  const BookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(customerBookingsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Bookings'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'History'),
            ],
            indicatorColor: AppTheme.primaryClay,
            labelColor: AppTheme.primaryClay,
          ),
        ),
        body: bookingsAsync.when(
          data: (bookings) {
            final upcoming = bookings.where((b) => 
              b.status != BookingStatus.completed && 
              b.status != BookingStatus.cancelled
            ).toList();
            
            final history = bookings.where((b) => 
              b.status == BookingStatus.completed || 
              b.status == BookingStatus.cancelled
            ).toList();

            return TabBarView(
              children: [
                _BookingList(bookings: upcoming, emptyMessage: 'No upcoming bookings'),
                _BookingList(bookings: history, emptyMessage: 'No booking history'),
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

class _BookingList extends StatelessWidget {
  final List<Booking> bookings;
  final String emptyMessage;

  const _BookingList({required this.bookings, required this.emptyMessage});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(child: Text(emptyMessage, style: const TextStyle(color: AppTheme.inkSoft)));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: bookings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BookingDetailsScreen(bookingId: booking.id),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.borderDivider),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.calendar_month, color: AppTheme.primaryClay),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.requiredService,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Text(
                        '${booking.date.day}/${booking.date.month}/${booking.date.year} • ${booking.startTime}',
                        style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Status: ${booking.status.name.replaceAll('_', ' ').toUpperCase()}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: _getStatusColor(booking.status),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppTheme.inkSoft),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.completed: return AppTheme.successGood;
      case BookingStatus.cancelled: return Colors.red;
      case BookingStatus.requested:
      case BookingStatus.pending_confirmation: return AppTheme.goldRating;
      default: return AppTheme.primaryClay;
    }
  }
}
