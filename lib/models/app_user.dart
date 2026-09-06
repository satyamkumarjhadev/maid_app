import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { customer, maid, admin }

class AppUser {
  final String uid;
  final String phone;
  final String? email;
  final String name;
  final UserRole role;
  final String? photoUrl;
  final String? address;
  final List<String> savedLocations;
  final DateTime createdAt;

  AppUser({
    required this.uid,
    required this.phone,
    this.email,
    required this.name,
    required this.role,
    this.photoUrl,
    this.address,
    this.savedLocations = const [],
    required this.createdAt,
  });

  factory AppUser.fromMap(Map<String, dynamic> data) {
    return AppUser(
      uid: data['uid'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'],
      name: data['name'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.name == data['role'],
        orElse: () => UserRole.customer,
      ),
      photoUrl: data['photoUrl'],
      address: data['address'],
      savedLocations: List<String>.from(data['savedLocations'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'phone': phone,
      'email': email,
      'name': name,
      'role': role.name,
      'photoUrl': photoUrl,
      'address': address,
      'savedLocations': savedLocations,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
