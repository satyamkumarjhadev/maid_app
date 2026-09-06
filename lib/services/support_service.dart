import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/support_ticket.dart';

class SupportService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> submitTicket(SupportTicket ticket) async {
    await _db.collection('support_tickets').add(ticket.toMap());
  }

  Stream<List<SupportTicket>> watchUserTickets(String userId) {
    return _db
        .collection('support_tickets')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => SupportTicket.fromMap(doc.data(), doc.id))
            .toList());
  }
}

final supportServiceProvider = Provider((ref) => SupportService());

final userTicketsProvider = StreamProvider.family<List<SupportTicket>, String>((ref, userId) {
  return ref.watch(supportServiceProvider).watchUserTickets(userId);
});
