import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // Stream of auth changes
  Stream<User?> get user => _auth.authStateChanges();

  // Sign up
  Future<UserCredential?> signUp({
    required String email, 
    required String password,
    required String name,
    required String consumerId,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      
      if (cred.user != null) {
        // Save profile to Realtime Database
        await _db.ref('users/${cred.user!.uid}').set({
          'name': name,
          'consumerId': consumerId,
          'email': email,
          'createdAt': ServerValue.timestamp,
        });
      }
      return cred;
    } catch (e) {
      print('AuthService: Sign Up Error: $e');
      return null;
    }
  }

  // Login
  Future<UserCredential?> login(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
    } catch (e) {
      print('AuthService: Login Error: $e');
      return null;
    }
  }

  // Forgot Password
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }
}
