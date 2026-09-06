import 'package:cloud_firestore/cloud_firestore.dart';

enum TicketStatus { open, inProgress, resolved, closed }

class SupportTicket {
  final String id;
  final String userId;
  final String userRole;
  final String category;
  final String subject;
  final String description;
  final TicketStatus status;
  final DateTime createdAt;

  SupportTicket({
    required this.id,
    required this.userId,
    required this.userRole,
    required this.category,
    required this.subject,
    required this.description,
    this.status = TicketStatus.open,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userRole': userRole,
      'category': category,
      'subject': subject,
      'description': description,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory SupportTicket.fromMap(Map<String, dynamic> data, String id) {
    return SupportTicket(
      id: id,
      userId: data['userId'] ?? '',
      userRole: data['userRole'] ?? '',
      category: data['category'] ?? 'General',
      subject: data['subject'] ?? '',
      description: data['description'] ?? '',
      status: TicketStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => TicketStatus.open,
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}
