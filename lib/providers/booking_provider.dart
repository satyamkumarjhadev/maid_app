import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/booking_service.dart';
import '../models/booking.dart';
import 'auth_provider.dart';

final customerBookingsProvider = StreamProvider<List<Booking>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(bookingServiceProvider).watchCustomerBookings(user.uid);
});

final maidBookingsProvider = StreamProvider<List<Booking>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(bookingServiceProvider).watchMaidBookings(user.uid);
});

final singleBookingProvider = StreamProvider.family<Booking, String>((ref, bookingId) {
  return ref.watch(bookingServiceProvider).watchBooking(bookingId);
});
