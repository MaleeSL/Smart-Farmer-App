import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> signUpUser({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = userCredential.user;

      if (user != null) {
        await user.updateDisplayName(name.trim());

        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': name.trim(),
          'email': email.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });

        return {
          'success': true,
          'message': 'Account created successfully',
        };
      }

      return {
        'success': false,
        'message': 'User creation failed',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': 'FirebaseAuthException: ${e.code} | ${e.message}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = userCredential.user;

      if (user != null) {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        final data = doc.data();

        return {
          'success': true,
          'name': data?['name'] ?? user.displayName ?? '',
          'email': data?['email'] ?? user.email ?? '',
        };
      }

      return {
        'success': false,
        'message': 'Login failed',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': 'FirebaseAuthException: ${e.code} | ${e.message}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  Future<void> logoutUser() async {
    await _auth.signOut();
  }
}