// ignore_for_file: use_build_context_synchronously

import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Authentication {
  // FirebaseAuth instance
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;

  /// 🔹 LOGIN FUNCTION
  /// Signs in the user using email and password.
  /// Returns [UserCredential] on success, or null on failure.
  Future<UserCredential?> login(String email, String password, BuildContext context) async {
    try {
      // Attempt to sign in
      UserCredential userCredential = await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      log('✅ Login successful: $userCredential');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      // Handle Firebase-specific exceptions
      log('❌ FirebaseAuthException (Login): ${e.message}');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Enter a valid email and password."),
          backgroundColor: Colors.red,
        ),
      );
      return null; // return null safely instead of forcing value
    } catch (e) {
      // Handle unexpected errors
      log('⚠ Unexpected error during login: $e');
      return null;
    }
  }

  /// 🔹 SIGNUP FUNCTION
  /// Creates a new user account using email and password.
  /// Returns [UserCredential] on success, or null on failure.
  Future<UserCredential?> signup(String email, String password, BuildContext context) async {
    try {
      // Attempt to create a new user
      UserCredential userCredential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      log('✅ Signup successful: $userCredential');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      // Handle Firebase-specific exceptions
      log('❌ FirebaseAuthException (Signup): ${e.message}');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Enter email and password properly."),
          backgroundColor: Colors.red,
        ),
      );
      return null;
    } catch (e) {
      // Handle unexpected errors
      log('⚠ Unexpected error during signup: $e');
      return null;
    }
  }

  /// 🔹 LOGOUT FUNCTION
  /// Signs out the currently logged-in user.
  Future<void> logout(BuildContext context) async {
    try {
      await firebaseAuth.signOut();
      log('✅ User signed out successfully');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Logged out successfully."),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      log('❌ Error signing out: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error logging out."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// 🔹 CURRENT USER
  /// Returns the currently logged-in Firebase user, if any.
  User? get currentUser => firebaseAuth.currentUser;
}