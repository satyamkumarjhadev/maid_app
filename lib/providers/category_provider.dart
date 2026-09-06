import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/service_category.dart';

final categoriesProvider = StreamProvider<List<ServiceCategory>>((ref) {
  return FirebaseFirestore.instance
      .collection('categories')
      .where('isActive', isEqualTo: true)
      .snapshots()
      .map((snapshot) {
    final categories = snapshot.docs
        .map((doc) => ServiceCategory.fromMap(doc.data(), doc.id))
        .toList();
    // Sort in memory to avoid requiring a composite index in development
    return categories..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  });
});
