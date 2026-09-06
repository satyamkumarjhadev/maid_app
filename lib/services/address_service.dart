import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_address.dart';

class AddressService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addAddress(String uid, UserAddress address) async {
    await _db.collection('users').doc(uid).collection('addresses').add(address.toMap());
  }

  Future<void> deleteAddress(String uid, String addressId) async {
    await _db.collection('users').doc(uid).collection('addresses').doc(addressId).delete();
  }

  Stream<List<UserAddress>> watchAddresses(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('addresses')
        .snapshots()
        .map((snap) => snap.docs.map((doc) => UserAddress.fromMap(doc.data(), doc.id)).toList());
  }
}

final addressServiceProvider = Provider((ref) => AddressService());

final userAddressesProvider = StreamProvider.family<List<UserAddress>, String>((ref, uid) {
  return ref.watch(addressServiceProvider).watchAddresses(uid);
});
