import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/coupon.dart';

class CouponService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<Coupon?> validateCoupon(String code, double bookingAmount) async {
    final query = await _db
        .collection('coupons')
        .where('code', isEqualTo: code.toUpperCase())
        .where('isActive', isEqualTo: true)
        .get();

    if (query.docs.isEmpty) {
      throw 'Invalid coupon code';
    }

    final coupon = Coupon.fromMap(query.docs.first.data(), query.docs.first.id);
    final now = DateTime.now();

    if (now.isBefore(coupon.startDate)) {
      throw 'Coupon is not active yet';
    }

    if (now.isAfter(coupon.expiryDate)) {
      throw 'Coupon has expired';
    }

    if (bookingAmount < coupon.minBookingAmount) {
      throw 'Minimum booking amount should be ₹${coupon.minBookingAmount.toInt()}';
    }

    if (coupon.currentUsageCount >= coupon.usageLimit) {
      throw 'Coupon usage limit reached';
    }

    return coupon;
  }

  Stream<List<Coupon>> fetchAvailableCoupons() {
    final now = DateTime.now();
    return _db
        .collection('coupons')
        .where('isActive', isEqualTo: true)
        .where('expiryDate', isGreaterThan: Timestamp.fromDate(now))
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => Coupon.fromMap(doc.data(), doc.id))
            .where((c) => c.startDate.isBefore(now)) // Extra check since Firestore can't do multiple range filters on different fields easily without index
            .toList());
  }

  Future<void> incrementUsage(String couponId) async {
    await _db.collection('coupons').doc(couponId).update({
      'currentUsageCount': FieldValue.increment(1),
    });
  }
}

final couponServiceProvider = Provider((ref) => CouponService());

final availableCouponsProvider = StreamProvider<List<Coupon>>((ref) {
  return ref.watch(couponServiceProvider).fetchAvailableCoupons();
});
