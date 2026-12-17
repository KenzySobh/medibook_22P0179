import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../contract/services.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore;
  final FirebaseAuth _auth;
  final FirebaseFirestore? _firestore;

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  Future<void> signIn(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Also saves accounts that were created before Firestore was added.
      unawaited(_saveUser(result.user));
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? e.code);
    }
  }

  @override
  Future<void> register(String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      unawaited(_saveUser(result.user));
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? e.code);
    }
  }

  /// Saves the user's profile in Firestore at users/{uid}.
  /// Never throws: the account already exists in Firebase Auth, so a Firestore
  /// problem must not look like a failed sign-in or registration.
  Future<void> _saveUser(User? user) async {
    if (user == null) return;
    try {
      final firestore = _firestore ?? FirebaseFirestore.instance;
      final createdAt = user.metadata.creationTime;
      await firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email,
        if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Could not save user to Firestore: $e');
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
