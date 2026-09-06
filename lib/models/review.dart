import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String? id;
  final String bookingId;
  final String customerId;
  final String customerName;
  final String maidId;
  final double rating;
  final String comment;
  final DateTime createdAt;

  Review({
    this.id,
    required this.bookingId,
    required this.customerId,
    required this.customerName,
    required this.maidId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'customerId': customerId,
      'customerName': customerName,
      'maidId': maidId,
      'rating': rating,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Review.fromMap(Map<String, dynamic> data, String id) {
    return Review(
      id: id,
      bookingId: data['bookingId'] ?? '',
      customerId: data['customerId'] ?? '',
      customerName: data['customerName'] ?? 'Customer',
      maidId: data['maidId'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      comment: data['comment'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}
