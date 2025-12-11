import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class AuthService {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current Firebase user
  firebase_auth.User? get currentFirebaseUser => _auth.currentUser;

  // Get current app user from Firestore
  Future<User?> getCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;

    try {
      final userDoc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (userDoc.exists) {
        return User.fromJson(userDoc.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges().asyncMap(
        (firebaseUser) async {
          if (firebaseUser == null) return null;
          final userDoc = await _firestore
              .collection('users')
              .doc(firebaseUser.uid)
              .get();
          if (userDoc.exists) {
            return User.fromJson(userDoc.data()!);
          }
          return null;
        },
      );

  Future<bool> login(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (userCredential.user != null) {
        // User logged in successfully
        return true;
      }
      return false;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An error occurred. Please try again.';
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    StudentRole? studentRole,
    String? studentId,
  }) async {
    try {
      // Create Firebase Auth user
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (userCredential.user != null) {
        final firebaseUser = userCredential.user!;

        // Create user document in Firestore
        final newUser = User(
          id: firebaseUser.uid,
          email: email.trim(),
          name: name.trim(),
          role: role,
          studentRole: studentRole,
          studentId: studentId?.trim(),
        );

        await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .set(newUser.toJson());

        return true;
      }
      return false;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An error occurred. Please try again.';
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw 'Error signing out. Please try again.';
    }
  }

  // Initialize default admin user (call this once manually or from admin panel)
  Future<void> initializeDefaultAdmin() async {
    try {
      // Check if admin already exists
      final adminQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: 'admin@campus.edu')
          .limit(1)
          .get();

      if (adminQuery.docs.isEmpty) {
        // Create admin user in Firebase Auth
        try {
          final adminCredential = await _auth.createUserWithEmailAndPassword(
            email: 'admin@campus.edu',
            password: 'admin123',
          );

          if (adminCredential.user != null) {
            final admin = User(
              id: adminCredential.user!.uid,
              email: 'admin@campus.edu',
              name: 'Admin User',
              role: UserRole.admin,
            );

            await _firestore
                .collection('users')
                .doc(adminCredential.user!.uid)
                .set(admin.toJson());
          }
        } on firebase_auth.FirebaseAuthException catch (e) {
          // Admin might already exist in Auth, check Firestore
          if (e.code == 'email-already-in-use') {
            // Admin exists in Auth, just ensure Firestore document exists
            final existingUser = await _auth.signInWithEmailAndPassword(
              email: 'admin@campus.edu',
              password: 'admin123',
            );
            if (existingUser.user != null) {
              final adminDoc = await _firestore
                  .collection('users')
                  .doc(existingUser.user!.uid)
                  .get();
              if (!adminDoc.exists) {
                final admin = User(
                  id: existingUser.user!.uid,
                  email: 'admin@campus.edu',
                  name: 'Admin User',
                  role: UserRole.admin,
                );
                await _firestore
                    .collection('users')
                    .doc(existingUser.user!.uid)
                    .set(admin.toJson());
              }
            }
          }
        }
      }
    } catch (e) {
      // Silently fail - admin might already exist
    }
  }

  String _handleAuthException(firebase_auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'operation-not-allowed':
        return 'Operation not allowed.';
      default:
        return 'An error occurred: ${e.message}';
    }
  }

  // Update user profile
  Future<void> updateUserProfile(User user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.id)
          .update(user.toJson());
    } catch (e) {
      throw 'Error updating profile. Please try again.';
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Error sending password reset email. Please try again.';
    }
  }
}
