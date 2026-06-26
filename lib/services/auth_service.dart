// lib/services/auth_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get userStream => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential?> signUp(
    String email,
    String password,
    String name,
  ) async {
    try {
      print('=== signUp called for: $email ===');

      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('=== Firebase Auth user created: ${credential.user?.uid} ===');

      await credential.user?.updateDisplayName(name);
      await credential.user?.reload();

      if (credential.user != null) {
        print('=== calling _saveUserProfile ===');
        await _saveUserProfile(credential.user!, email, name);
      } else {
        print('=== credential.user is NULL — profile not saved ===');
      }

      return credential;
    } catch (e) {
      print('=== signUp error: $e ===');
      rethrow;
    }
  }

  Future<UserCredential?> signIn(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update lastSeen on every login
      if (result.user != null) {
        await _saveUserProfile(result.user!, email, null);
      }

      return result;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      return await _auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _saveUserProfile(User user, String email, String? name) async {
    try {
      final docRef = _db.collection('users').doc(user.uid);
      final existing = await docRef.get();

      if (!existing.exists) {
        // First time — create full profile
        await docRef.set({
          'uid': user.uid,
          'name': name ?? user.displayName ?? email.split('@')[0],
          'email': email,
          'registeredAt': FieldValue.serverTimestamp(),
          'isActive': true,
        });
        print('=== user profile created: $email ===');
      } else {
        // Returning user — just update lastSeen
        await docRef.update({'lastSeen': FieldValue.serverTimestamp()});
        print('=== lastSeen updated: $email ===');
      }
    } catch (e) {
      print('=== _saveUserProfile error: $e ===');
    }
  }
}
