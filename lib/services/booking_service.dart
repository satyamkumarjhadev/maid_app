import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/booking.dart';
import 'coupon_service.dart';

class BookingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final Ref _ref;

  BookingService(this._ref);

  Future<String> createBooking(Booking booking) async {
    final docRef = _db.collection('bookings').doc();
    final bookingData = booking.toMap();
    bookingData['createdAt'] = FieldValue.serverTimestamp();
    
    await docRef.set(bookingData);

    // If a coupon was applied, increment its usage
    if (booking.appliedCouponCode != null) {
      final couponQuery = await _db
          .collection('coupons')
          .where('code', isEqualTo: booking.appliedCouponCode)
          .get();
      if (couponQuery.docs.isNotEmpty) {
        await _ref.read(couponServiceProvider).incrementUsage(couponQuery.docs.first.id);
      }
    }

    return docRef.id;
  }

  Future<void> updateBookingStatus(String bookingId, BookingStatus status) async {
    await _db.collection('bookings').doc(bookingId).update({
      'status': status.name,
    });
  }

  Future<void> cancelBooking(String bookingId, {required String reason, double charges = 0.0}) async {
    await _db.collection('bookings').doc(bookingId).update({
      'status': BookingStatus.cancelled.name,
      'cancellationReason': reason,
      'cancellationCharges': charges,
      'refundAmount': FieldValue.increment(-charges), // Simplified refund logic
    });
  }

  Future<void> rescheduleBooking(String bookingId, {required DateTime newDate, required String newTime}) async {
    final doc = await _db.collection('bookings').doc(bookingId).get();
    final oldDate = (doc.data()?['date'] as Timestamp).toDate();

    await _db.collection('bookings').doc(bookingId).update({
      'date': Timestamp.fromDate(newDate),
      'startTime': newTime,
      'originalDate': Timestamp.fromDate(oldDate),
      'status': BookingStatus.requested.name, // Reset to requested for maid re-approval
    });
  }

  Stream<List<Booking>> watchCustomerBookings(String customerId) {
    return _db
        .collection('bookings')
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map((snap) {
      final bookings = snap.docs.map((doc) => Booking.fromMap(doc.data(), doc.id)).toList();
      // Sort in memory to avoid index requirement for development
      return bookings..sort((a, b) => b.date.compareTo(a.date));
    });
  }

  Stream<List<Booking>> watchMaidBookings(String maidId) {
    return _db
        .collection('bookings')
        .where('maidId', isEqualTo: maidId)
        .snapshots()
        .map((snap) {
      final bookings = snap.docs.map((doc) => Booking.fromMap(doc.data(), doc.id)).toList();
      // Sort in memory to avoid index requirement for development
      return bookings..sort((a, b) => b.date.compareTo(a.date));
    });
  }

  Stream<Booking> watchBooking(String bookingId) {
    return _db
        .collection('bookings')
        .doc(bookingId)
        .snapshots()
        .map((snap) => Booking.fromMap(snap.data()!, snap.id));
  }
}

final bookingServiceProvider = Provider((ref) => BookingService(ref));
