import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/maid.dart';

final maidsStreamProvider = StreamProvider<List<Maid>>((ref) {
  return FirebaseFirestore.instance.collection('maids').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) => Maid.fromMap(doc.data())).toList();
  });
});

final singleMaidProvider = StreamProvider.family<Maid?, String>((ref, maidId) {
  return FirebaseFirestore.instance.collection('maids').doc(maidId).snapshots().map((doc) => doc.exists ? Maid.fromMap(doc.data()!) : null);
});

final topRatedMaidsProvider = StreamProvider<List<Maid>>((ref) {
  return FirebaseFirestore.instance.collection('maids').snapshots().map((snapshot) {
    final maids = snapshot.docs.map((doc) => Maid.fromMap(doc.data())).toList();
    // Show if either verified is true (legacy) OR verificationStatus is approved (new)
    return maids.where((m) => m.verified || m.verificationStatus == MaidVerificationStatus.approved).toList()..sort((a, b) => b.rating.compareTo(a.rating));
  });
});
