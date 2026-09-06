import 'package:cloud_firestore/cloud_firestore.dart';

enum DiscountType { percentage, fixed }

class Coupon {
  final String id;
  final String code;
  final DiscountType discountType;
  final double discountValue;
  final double minBookingAmount;
  final double maxDiscount;
  final DateTime startDate;
  final DateTime expiryDate;
  final int usageLimit;
  final int currentUsageCount;
  final bool isActive;

  Coupon({
    required this.id,
    required this.code,
    required this.discountType,
    required this.discountValue,
    required this.minBookingAmount,
    required this.maxDiscount,
    required this.startDate,
    required this.expiryDate,
    required this.usageLimit,
    this.currentUsageCount = 0,
    this.isActive = true,
  });

  factory Coupon.fromMap(Map<String, dynamic> data, String id) {
    return Coupon(
      id: id,
      code: data['code'] ?? '',
      discountType: DiscountType.values.firstWhere(
        (e) => e.name == (data['discountType'] ?? 'percentage'),
        orElse: () => DiscountType.percentage,
      ),
      discountValue: (data['discountValue'] ?? 0.0).toDouble(),
      minBookingAmount: (data['minBookingAmount'] ?? 0.0).toDouble(),
      maxDiscount: (data['maxDiscount'] ?? 0.0).toDouble(),
      startDate: (data['startDate'] as Timestamp).toDate(),
      expiryDate: (data['expiryDate'] as Timestamp).toDate(),
      usageLimit: data['usageLimit'] ?? 0,
      currentUsageCount: data['currentUsageCount'] ?? 0,
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'discountType': discountType.name,
      'discountValue': discountValue,
      'minBookingAmount': minBookingAmount,
      'maxDiscount': maxDiscount,
      'startDate': Timestamp.fromDate(startDate),
      'expiryDate': Timestamp.fromDate(expiryDate),
      'usageLimit': usageLimit,
      'currentUsageCount': currentUsageCount,
      'isActive': isActive,
    };
  }

  double calculateDiscount(double amount) {
    if (discountType == DiscountType.fixed) {
      return discountValue > amount ? amount : discountValue;
    } else {
      double discount = amount * (discountValue / 100);
      return discount > maxDiscount ? maxDiscount : discount;
    }
  }
}
