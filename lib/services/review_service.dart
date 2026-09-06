import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/review.dart';

class ReviewService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> submitReview(Review review) async {
    final batch = _db.batch();

    // 1. Save review document
    final reviewRef = _db.collection('reviews').doc();
    batch.set(reviewRef, review.toMap());

    // 2. Mark booking as reviewed (optional but good for UI state)
    final bookingRef = _db.collection('bookings').doc(review.bookingId);
    batch.update(bookingRef, {'isReviewed': true});

    await batch.commit();

    // 3. Update Maid's average rating
    await _updateMaidRating(review.maidId);
  }

  Future<void> _updateMaidRating(String maidId) async {
    final reviewsQuery = await _db
        .collection('reviews')
        .where('maidId', isEqualTo: maidId)
        .get();

    if (reviewsQuery.docs.isEmpty) return;

    double totalRating = 0;
    for (var doc in reviewsQuery.docs) {
      totalRating += (doc.data()['rating'] ?? 0).toDouble();
    }

    double averageRating = totalRating / reviewsQuery.docs.length;
    
    await _db.collection('maids').doc(maidId).update({
      'rating': double.parse(averageRating.toStringAsFixed(1)),
      'ratingCount': reviewsQuery.docs.length,
    });
  }

  Stream<List<Review>> watchMaidReviews(String maidId) {
    return _db
        .collection('reviews')
        .where('maidId', isEqualTo: maidId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => Review.fromMap(doc.data(), doc.id)).toList());
  }
}

final reviewServiceProvider = Provider((ref) => ReviewService());
