import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class SeedService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<void> seedDummyData() async {
    // 1. Seed Categories (Section 4.3)
    final List<Map<String, dynamic>> categories = [
      {'label': 'Full-Time Maid', 'sortOrder': 1},
      {'label': 'Part-Time Maid', 'sortOrder': 2},
      {'label': 'Daily Maid', 'sortOrder': 3},
      {'label': 'Hourly Maid', 'sortOrder': 4},
      {'label': 'Live-In Maid', 'sortOrder': 5},
      {'label': 'Cleaning', 'sortOrder': 6},
      {'label': 'Cooking', 'sortOrder': 7},
      {'label': 'Washing Clothes', 'sortOrder': 8},
      {'label': 'Utensil Cleaning', 'sortOrder': 9},
      {'label': 'Baby Care', 'sortOrder': 10},
      {'label': 'Elderly Care', 'sortOrder': 11},
      {'label': 'Patient Care', 'sortOrder': 12},
      {'label': 'Housekeeping', 'sortOrder': 13},
    ];

    final WriteBatch batch = _db.batch();

    for (var cat in categories) {
      final docId = cat['label'].toString().toLowerCase().replaceAll(' ', '_');
      batch.set(_db.collection('categories').doc(docId), {
        ...cat,
        'isActive': true,
      });
    }
    final List<Map<String, dynamic>> dummyMaids = [
      {
        'uid': 'maid_1',
        'name': 'Sunita Sharma',
        'phone': '9876543210',
        'photoUrl': 'https://i.pravatar.cc/150?u=maid1',
        'skills': ['Cooking', 'Cleaning'],
        'serviceCategories': ['Full-Time', 'Part-Time'],
        'serviceArea': 'Indirapuram',
        'experienceYears': 5,
        'languages': ['Hindi', 'English'],
        'pricePerDay': 500.0,
        'pricePerHour': 100.0,
        'rating': 4.8,
        'ratingCount': 120,
        'verified': true,
        'verificationStatus': 'approved',
        'availability': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'uid': 'maid_2',
        'name': 'Anita Devi',
        'phone': '9876543211',
        'photoUrl': 'https://i.pravatar.cc/150?u=maid2',
        'skills': ['Baby Care', 'Cleaning'],
        'serviceCategories': ['Live-In', 'Full-Time'],
        'serviceArea': 'Vaishali',
        'experienceYears': 8,
        'languages': ['Hindi'],
        'pricePerDay': 600.0,
        'pricePerHour': 120.0,
        'rating': 4.9,
        'ratingCount': 85,
        'verified': true,
        'verificationStatus': 'approved',
        'availability': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'uid': 'maid_3',
        'name': 'Pooja Kumari',
        'phone': '9876543212',
        'photoUrl': 'https://i.pravatar.cc/150?u=maid3',
        'skills': ['Elderly Care', 'Cooking'],
        'serviceCategories': ['Hourly', 'Part-Time'],
        'serviceArea': 'Vasundhara',
        'experienceYears': 3,
        'languages': ['Hindi', 'Punjabi'],
        'pricePerDay': 450.0,
        'pricePerHour': 90.0,
        'rating': 4.5,
        'ratingCount': 45,
        'verified': false,
        'availability': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];



    for (var maid in dummyMaids) {
      // Add to users collection
      DocumentReference userRef = _db.collection('users').doc(maid['uid']);
      batch.set(userRef, {
        'uid': maid['uid'],
        'name': maid['name'],
        'phone': maid['phone'],
        'role': 'maid',
        'photoUrl': maid['photoUrl'],
        'createdAt': maid['createdAt'],
      });

      // Add to maids collection
      DocumentReference maidRef = _db.collection('maids').doc(maid['uid']);
      batch.set(maidRef, maid);
    }

    // 3. Seed Dummy Coupons
    final List<Map<String, dynamic>> coupons = [
      {
        'code': 'WELCOME10',
        'discountType': 'percentage',
        'discountValue': 10.0,
        'minBookingAmount': 100.0,
        'maxDiscount': 100.0,
        'startDate': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 1))),
        'expiryDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 30))),
        'usageLimit': 1000,
        'currentUsageCount': 0,
        'isActive': true,
      },
      {
        'code': 'FLAT50',
        'discountType': 'fixed',
        'discountValue': 50.0,
        'minBookingAmount': 300.0,
        'maxDiscount': 50.0,
        'startDate': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 1))),
        'expiryDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 30))),
        'usageLimit': 500,
        'currentUsageCount': 0,
        'isActive': true,
      }
    ];

    for (var coupon in coupons) {
      batch.set(_db.collection('coupons').doc(), coupon);
    }

    await batch.commit();
    print('Dummy data seeded successfully!');
  }
}
