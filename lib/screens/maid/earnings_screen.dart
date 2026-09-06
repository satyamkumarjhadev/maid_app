import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../models/booking.dart';
import '../../providers/booking_provider.dart';

class MaidEarningsScreen extends ConsumerWidget {
  const MaidEarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(maidBookingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Earnings & Payments'),
        centerTitle: true,
      ),
      body: bookingsAsync.when(
        data: (bookings) {
          final completed = bookings.where((b) => b.status == BookingStatus.completed).toList();
          double totalEarnings = completed.fold(0, (sum, item) => sum + item.totalAmount);
          double pendingAmount = bookings.where((b) => b.status != BookingStatus.completed && b.status != BookingStatus.cancelled).fold(0, (sum, item) => sum + item.totalAmount);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Premium Earnings Card
                Container(
                  padding: const EdgeInsets.all(24),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryTeal, Color(0xFF006666)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(color: AppTheme.primaryTeal.withAlpha(80), blurRadius: 20, offset: const Offset(0, 10)),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text('Total Net Earnings', style: TextStyle(color: Colors.white70, fontSize: 14)),
                      const SizedBox(height: 8),
                      Text('₹${totalEarnings.toInt()}', style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _SmallStat(label: 'Pending', value: '₹${pendingAmount.toInt()}', color: Colors.white),
                          Container(width: 1, height: 30, color: Colors.white24),
                          _SmallStat(label: 'Completed', value: completed.length.toString(), color: Colors.white),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 40),
                Text('Recent Transactions', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                
                if (completed.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Text('No earnings yet. Complete tasks to see data.', style: TextStyle(color: AppTheme.inkSoft)),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: completed.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final booking = completed[index];
                      return _ModernEarningTile(
                        service: booking.requiredService,
                        amount: booking.totalAmount.toInt().toString(),
                        date: '${booking.date.day} Oct, 2023',
                      );
                    },
                  ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _SmallStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SmallStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label, style: TextStyle(color: color.withAlpha(150), fontSize: 11)),
      ],
    );
  }
}

class _ModernEarningTile extends StatelessWidget {
  final String service;
  final String amount;
  final String date;

  const _ModernEarningTile({required this.service, required this.amount, required this.date});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderDivider),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppTheme.successGood.withAlpha(30), shape: BoxShape.circle),
            child: const Icon(Icons.add, color: AppTheme.successGood, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(service, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(date, style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
              ],
            ),
          ),
          Text('+ ₹$amount', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.successGood, fontSize: 16)),
        ],
      ),
    );
  }
}
