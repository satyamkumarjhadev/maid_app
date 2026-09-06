import 'package:flutter/material.dart';
import '../../core/theme.dart';
import 'booking_track_screen.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final String maidName;
  final String bookingId;
  const BookingConfirmationScreen({super.key, required this.maidName, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, size: 80, color: AppTheme.successGood),
              const SizedBox(height: 24),
              Text('Booking confirmed', style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 8),
              Text(
                'Your sakhi $maidName will arrive at the scheduled time.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.inkSoft),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookingTrackScreen(bookingId: bookingId),
                    ),
                  );
                },
                child: const Text('Track booking'),
              ),
              TextButton(
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
