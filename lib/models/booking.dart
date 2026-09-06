import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingStatus {
  requested,
  pending_confirmation,
  confirmed,
  maid_assigned,
  maid_on_the_way,
  service_started,
  completed,
  cancelled
}

class Booking {
  final String id;
  final String customerId;
  final String maidId;
  final String serviceCategory;
  final String requiredService;
  final DateTime date;
  final String startTime;
  final int durationHours;
  final String frequency;
  final String address;
  final String specialRequirements;
  final String paymentMethod; // 'cash' or 'online'
  final BookingStatus status;
  final double totalAmount;
  final String paymentStatus;
  final String? cancellationReason;
  final double? cancellationCharges;
  final double? refundAmount;
  final DateTime? originalDate; // For rescheduling reference
  final bool isReviewed;
  final String? appliedCouponCode;
  final double discountAmount;

  Booking({
    required this.id,
    required this.customerId,
    required this.maidId,
    required this.serviceCategory,
    required this.requiredService,
    required this.date,
    required this.startTime,
    required this.durationHours,
    required this.frequency,
    required this.address,
    required this.specialRequirements,
    required this.paymentMethod,
    required this.status,
    required this.totalAmount,
    required this.paymentStatus,
    this.cancellationReason,
    this.cancellationCharges,
    this.refundAmount,
    this.originalDate,
    this.isReviewed = false,
    this.appliedCouponCode,
    this.discountAmount = 0.0,
  });

  factory Booking.fromMap(Map<String, dynamic> data, String id) {
    return Booking(
      id: id,
      customerId: data['customerId'] ?? '',
      maidId: data['maidId'] ?? '',
      serviceCategory: data['serviceCategory'] ?? '',
      requiredService: data['requiredService'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      startTime: data['startTime'] ?? '',
      durationHours: data['durationHours'] ?? 1,
      frequency: data['frequency'] ?? 'one-time',
      address: data['address'] ?? '',
      specialRequirements: data['specialRequirements'] ?? '',
      paymentMethod: data['paymentMethod'] ?? 'online',
      status: BookingStatus.values.firstWhere((e) => e.name == data['status']),
      totalAmount: (data['totalAmount'] ?? 0.0).toDouble(),
      paymentStatus: data['paymentStatus'] ?? 'unpaid',
      cancellationReason: data['cancellationReason'],
      cancellationCharges: (data['cancellationCharges'] ?? 0.0).toDouble(),
      refundAmount: (data['refundAmount'] ?? 0.0).toDouble(),
      originalDate: data['originalDate'] != null ? (data['originalDate'] as Timestamp).toDate() : null,
      isReviewed: data['isReviewed'] ?? false,
      appliedCouponCode: data['appliedCouponCode'],
      discountAmount: (data['discountAmount'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'maidId': maidId,
      'serviceCategory': serviceCategory,
      'requiredService': requiredService,
      'date': Timestamp.fromDate(date),
      'startTime': startTime,
      'durationHours': durationHours,
      'frequency': frequency,
      'address': address,
      'specialRequirements': specialRequirements,
      'paymentMethod': paymentMethod,
      'status': status.name,
      'totalAmount': totalAmount,
      'paymentStatus': paymentStatus,
      'cancellationReason': cancellationReason,
      'cancellationCharges': cancellationCharges,
      'refundAmount': refundAmount,
      'originalDate': originalDate != null ? Timestamp.fromDate(originalDate!) : null,
      'isReviewed': isReviewed,
      'appliedCouponCode': appliedCouponCode,
      'discountAmount': discountAmount,
    };
  }
}
