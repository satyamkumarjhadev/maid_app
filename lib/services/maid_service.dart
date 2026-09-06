import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/maid.dart';

class MaidService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<void> updateMaidProfile(Maid maid) async {
    await _db.collection('maids').doc(maid.uid).set(maid.toMap(), SetOptions(merge: true));
  }

  Future<String> uploadDocument(String uid, File file, String type) async {
    final ref = _storage.ref().child('maids/$uid/documents/$type/${DateTime.now().millisecondsSinceEpoch}.jpg');
    final uploadTask = await ref.putFile(file);
    return await uploadTask.ref.getDownloadURL();
  }

  Future<void> approveMaid(String uid) async {
    await _db.collection('maids').doc(uid).update({
      'verified': true,
      'verificationStatus': MaidVerificationStatus.approved.name,
    });
  }

  Future<void> rejectMaid(String uid) async {
    await _db.collection('maids').doc(uid).update({
      'verified': false,
      'verificationStatus': MaidVerificationStatus.rejected.name,
    });
  }

  Stream<List<Maid>> watchAllMaids() {
    return _db.collection('maids').snapshots().map((snap) {
      return snap.docs.map((doc) => Maid.fromMap(doc.data())).toList();
    });
  }

  Stream<Maid?> watchMaidProfile(String uid) {
    return _db.collection('maids').doc(uid).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return Maid.fromMap(snap.data()!);
    });
  }
}

final maidServiceProvider = Provider((ref) => MaidService());

final currentMaidProvider = StreamProvider.family<Maid?, String>((ref, uid) {
  return ref.watch(maidServiceProvider).watchMaidProfile(uid);
});
