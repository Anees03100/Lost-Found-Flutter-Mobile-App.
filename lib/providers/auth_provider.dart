// lib/providers/auth_provider.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lost_found_app/services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  User? _user;

  bool get loading => _isLoading;
  User? get user => _user;

  // Keep this getter so existing code using auth.authStateChanges still works
  Stream<User?> get authStateChanges => _authService.userStream;

  AuthProvider() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) async {
      _user = user;

      // Safety net — if user is logged in but has no Firestore profile,
      // create one automatically. Handles edge cases silently.
      if (user != null) {
        await _ensureProfileExists(user);
      }

      notifyListeners();
    });
  }

  Future<void> _ensureProfileExists(User user) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!doc.exists) {
        final email = user.email ?? '';
        final name = user.displayName ?? email.split('@')[0];

        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': name,
          'email': email,
          'registeredAt': FieldValue.serverTimestamp(),
          'isActive': true,
        });
        print('=== profile created via safety net for: $email ===');
      }
    } catch (e) {
      print('=== _ensureProfileExists error: $e ===');
    }
  }

  Future<String?> handleSignUp(
    String email,
    String password,
    String name,
  ) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.signUp(email, password, name);
      _user = FirebaseAuth.instance.currentUser;
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }

  Future<String?> handleSignIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.signIn(email, password);
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    await _authService.signOut();
    _isLoading = false;
    notifyListeners();
  }

  // Keep signOut as alias so ProfileScreen works without changes
  Future<void> signOut() async => await logout();
}
