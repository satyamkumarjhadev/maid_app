import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/maid_provider.dart';
import '../../providers/booking_provider.dart';
import '../../services/booking_service.dart';
import '../../models/booking.dart';
import '../../services/maid_service.dart';
import 'maid_main_screen.dart';

class MaidDashboardContent extends ConsumerStatefulWidget {
  const MaidDashboardContent({super.key});

  @override
  ConsumerState<MaidDashboardContent> createState() => _MaidDashboardContentState();
}

class _MaidDashboardContentState extends ConsumerState<MaidDashboardContent> {
  bool _isAvailable = true;

  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(userProfileProvider).value;
    final bookingsAsync = ref.watch(maidBookingsProvider);
    final maidDataAsync = ref.watch(currentMaidProvider(userProfile?.uid ?? ''));

    return CustomScrollView(
      slivers: [
        // Modern Premium Header for Maid
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
            decoration: const BoxDecoration(
              color: AppTheme.primaryTeal,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome back,', style: TextStyle(color: Colors.white.withAlpha(180), fontSize: 16)),
                        Text(userProfile?.name ?? "Sakhi",
                            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(40),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star, color: Colors.orange, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            maidDataAsync.value?.rating.toString() ?? '5.0',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                
                // Availability Card inside Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 15)],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _isAvailable ? AppTheme.primaryTint : Colors.red.withAlpha(30),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isAvailable ? Icons.check_circle_outline : Icons.do_not_disturb_on_outlined,
                          color: _isAvailable ? AppTheme.primaryTeal : Colors.red,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isAvailable ? 'Currently Available' : 'On Leave / Busy',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              _isAvailable ? 'Accepting new bookings' : 'Hidden from search results',
                              style: const TextStyle(color: AppTheme.inkSoft, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: _isAvailable,
                        onChanged: (val) => setState(() => _isAvailable = val),
                        activeColor: AppTheme.primaryTeal,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Quick Stats Row
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                _StatItem(
                  label: 'Today\'s Task',
                  value: '03',
                  icon: Icons.today,
                  color: Colors.blue.withAlpha(30),
                  iconColor: Colors.blue,
                ),
                const SizedBox(width: 16),
                _StatItem(
                  label: 'New Requests',
                  value: bookingsAsync.value?.where((b) => b.status == BookingStatus.requested).length.toString() ?? '0',
                  icon: Icons.notifications_active_outlined,
                  color: Colors.orange.withAlpha(30),
                  iconColor: Colors.orange,
                ),
              ],
            ),
          ),
        ),

        // Booking Requests Section
        SliverPadding(
          padding: const EdgeInsets.all(24),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Active Bookings', style: Theme.of(context).textTheme.titleLarge),
                    TextButton(
                      onPressed: () => ref.read(maidTabProvider.notifier).state = 1,
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                bookingsAsync.when(
                  data: (bookings) {
                    final active = bookings.where((b) => b.status != BookingStatus.completed && b.status != BookingStatus.cancelled).toList();
                    if (active.isEmpty) {
                      return _buildEmptyState();
                    }
                    return Column(
                      children: active.take(3).map((booking) => _ModernBookingCard(
                        booking: booking,
                        onAccept: () => ref.read(bookingServiceProvider).updateBookingStatus(booking.id, BookingStatus.confirmed),
                        onReject: () => ref.read(bookingServiceProvider).updateBookingStatus(booking.id, BookingStatus.cancelled),
                        onNext: () => _handleNextStep(ref, booking),
                      )).toList(),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _handleNextStep(WidgetRef ref, Booking booking) {
    final service = ref.read(bookingServiceProvider);
    if (booking.status == BookingStatus.confirmed) {
      service.updateBookingStatus(booking.id, BookingStatus.maid_on_the_way);
    } else if (booking.status == BookingStatus.maid_on_the_way) {
      service.updateBookingStatus(booking.id, BookingStatus.service_started);
    } else if (booking.status == BookingStatus.service_started) {
      service.updateBookingStatus(booking.id, BookingStatus.completed);
    }
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.surfaceFresh,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Icon(Icons.assignment_turned_in_outlined, size: 48, color: AppTheme.inkSoft.withAlpha(100)),
          const SizedBox(height: 16),
          const Text('No active bookings', style: TextStyle(fontWeight: FontWeight.bold)),
          const Text('Switch on availability to get requests', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color iconColor;

  const _StatItem({required this.label, required this.value, required this.icon, required this.color, required this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 10)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(height: 16),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _ModernBookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onNext;

  const _ModernBookingCard({required this.booking, required this.onAccept, required this.onReject, required this.onNext});

  @override
  Widget build(BuildContext context) {
    String actionLabel = '';
    if (booking.status == BookingStatus.confirmed) actionLabel = 'Start Journey';
    if (booking.status == BookingStatus.maid_on_the_way) actionLabel = 'Arrived & Start';
    if (booking.status == BookingStatus.service_started) actionLabel = 'Finish Task';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderDivider),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(backgroundColor: AppTheme.primaryTint, child: Icon(Icons.person_outline, color: AppTheme.primaryTeal)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.requiredService, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(booking.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppTheme.primaryTint, borderRadius: BorderRadius.circular(8)),
                child: Text(booking.status.name.replaceAll('_', ' ').toUpperCase(), style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryTeal)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.access_time, size: 14, color: AppTheme.inkSoft),
              const SizedBox(width: 6),
              Text(booking.startTime, style: const TextStyle(fontSize: 13, color: AppTheme.inkText, fontWeight: FontWeight.w500)),
              const Spacer(),
              Text('₹${booking.totalAmount.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryTeal)),
            ],
          ),
          if (booking.status == BookingStatus.requested) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    child: const Text('Decline'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ] else if (actionLabel.isNotEmpty) ...[
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryTint,
                foregroundColor: AppTheme.primaryTeal,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(actionLabel),
            ),
          ],
        ],
      ),
    );
  }
}
