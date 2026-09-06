import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<void> sendOTP({
    required String phone,
    required Function(String verificationId) onCodeSent,
    required Function(FirebaseAuthException e) onFailed,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: '+91$phone',
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: onFailed,
      codeSent: (String verificationId, int? resendToken) {
        onCodeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  Future<void> verifyOTP({
    required String verificationId,
    required String smsCode,
    required String name,
    required UserRole role,
    bool isLogin = false,
  }) async {
    PhoneAuthCredential credential = PhoneAuthProvider.credential(verificationId: verificationId, smsCode: smsCode);

    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user;

    if (user != null && isLogin) {
      // Check if user document exists in Firestore
      final userDoc = await _db.collection('users').doc(user.uid).get();
      if (!userDoc.exists) {
        // If it's a login attempt but user doesn't exist, sign them out and throw error
        await _auth.signOut();
        throw 'Account not found. Please register first to join SakhiCare.';
      }
    }

    await _handleUserSetup(user, name, role);
  }

  Future<void> signInWithEmail({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String phone,
    required UserRole role,
    File? profileImage,
  }) async {
    final userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    
    String? photoUrl;
    if (profileImage != null && userCredential.user != null) {
      final ref = _storage.ref().child('users/${userCredential.user!.uid}/profile.jpg');
      await ref.putFile(profileImage);
      photoUrl = await ref.getDownloadURL();
    }

    await _handleUserSetup(userCredential.user, name, role, email: email, phone: phone, photoUrl: photoUrl);
  }

  Future<void> _handleUserSetup(User? user, String name, UserRole role, {String? email, String? phone, String? photoUrl}) async {
    if (user != null) {
      final userDoc = await _db.collection('users').doc(user.uid).get();
      if (!userDoc.exists) {
        final appUser = AppUser(
          uid: user.uid,
          phone: phone ?? user.phoneNumber ?? '',
          email: email,
          name: name,
          role: role,
          photoUrl: photoUrl,
          createdAt: DateTime.now(),
        );
        await _db.collection('users').doc(user.uid).set(appUser.toMap());

        if (role == UserRole.maid) {
          await _db.collection('maids').doc(user.uid).set({
            'uid': user.uid,
            'name': name,
            'phone': appUser.phone,
            'email': email,
            'photoUrl': photoUrl,
            'verified': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }
    }
  }

  Future<void> changePassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.updatePassword(newPassword);
    } else {
      throw 'User not logged in';
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}

final authServiceProvider = Provider((ref) => AuthService());
