import 'package:cloud_firestore/cloud_firestore.dart';

enum MaidVerificationStatus { pending, approved, rejected }

class Maid {
  final String uid;
  final String name;
  final String phone;
  final String? email;
  final String? photoUrl;
  final int age;
  final String gender;
  final List<String> skills;
  final List<String> serviceCategories;
  final String serviceArea;
  final List<String> languages;
  final String workingHours;
  final bool availability;
  final double rating;
  final int ratingCount;
  final bool verified;
  final MaidVerificationStatus verificationStatus;
  final Map<String, String> documents; // documentType -> url
  final double pricePerDay;
  final double pricePerHour;
  final int experienceYears;

  Maid({
    required this.uid,
    required this.name,
    required this.phone,
    this.email,
    this.photoUrl,
    required this.age,
    required this.gender,
    required this.skills,
    required this.serviceCategories,
    required this.serviceArea,
    required this.languages,
    required this.workingHours,
    required this.availability,
    required this.rating,
    required this.ratingCount,
    required this.verified,
    this.verificationStatus = MaidVerificationStatus.pending,
    this.documents = const {},
    required this.pricePerDay,
    required this.pricePerHour,
    required this.experienceYears,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'email': email,
      'photoUrl': photoUrl,
      'age': age,
      'gender': gender,
      'skills': skills,
      'serviceCategories': serviceCategories,
      'serviceArea': serviceArea,
      'languages': languages,
      'workingHours': workingHours,
      'availability': availability,
      'rating': rating,
      'ratingCount': ratingCount,
      'verified': verified,
      'verificationStatus': verificationStatus.name,
      'documents': documents,
      'pricePerDay': pricePerDay,
      'pricePerHour': pricePerHour,
      'experienceYears': experienceYears,
    };
  }

  bool get isProfileComplete => skills.isNotEmpty && serviceArea.isNotEmpty && age > 0;

  factory Maid.fromMap(Map<String, dynamic> data) {
    return Maid(
      uid: data['uid'] ?? '',
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'],
      photoUrl: data['photoUrl'],
      age: data['age'] ?? 0,
      gender: data['gender'] ?? 'Female',
      skills: List<String>.from(data['skills'] ?? []),
      serviceCategories: List<String>.from(data['serviceCategories'] ?? []),
      serviceArea: data['serviceArea'] ?? '',
      languages: List<String>.from(data['languages'] ?? []),
      workingHours: data['workingHours'] ?? '',
      availability: data['availability'] ?? true,
      rating: (data['rating'] ?? 0.0).toDouble(),
      ratingCount: data['ratingCount'] ?? 0,
      verified: data['verified'] ?? false,
      verificationStatus: MaidVerificationStatus.values.firstWhere(
        (e) => e.name == (data['verificationStatus'] ?? 'pending'),
        orElse: () => MaidVerificationStatus.pending,
      ),
      documents: Map<String, String>.from(data['documents'] ?? {}),
      pricePerDay: (data['pricePerDay'] ?? 0.0).toDouble(),
      pricePerHour: (data['pricePerHour'] ?? 0.0).toDouble(),
      experienceYears: data['experienceYears'] ?? 0,
    );
  }
}
