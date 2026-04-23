import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../domain/entities/user.dart';

class FirebaseAuthDataSource {
  firebase_auth.FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;

  firebase_auth.FirebaseAuth get auth {
    if (_auth == null) {
      try {
        if (Firebase.apps.isNotEmpty) {
          _auth = firebase_auth.FirebaseAuth.instance;
        } else {
          throw Exception('Firebase not initialized');
        }
      } catch (e) {
        throw Exception('Firebase not initialized: $e');
      }
    }
    return _auth!;
  }

  FirebaseFirestore get firestore {
    if (_firestore == null) {
      try {
        if (Firebase.apps.isNotEmpty) {
          _firestore = FirebaseFirestore.instance;
        } else {
          throw Exception('Firebase not initialized');
        }
      } catch (e) {
        throw Exception('Firebase not initialized: $e');
      }
    }
    return _firestore!;
  }

  Future<User?> getCurrentUser() async {
    try {
      if (Firebase.apps.isEmpty) return null;
      final firebaseUser = auth.currentUser;
      if (firebaseUser == null) return null;

      final userDoc = await firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();
      if (!userDoc.exists) return null;

      return User.fromMap({'uid': firebaseUser.uid, ...userDoc.data()!});
    } catch (e) {
      return null;
    }
  }

  Future<User> signInWithEmailAndPassword(String email, String password) async {
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase not initialized. Please configure Firebase first.');
    }
    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        throw Exception('Failed to sign in: No user returned');
      }

      final userDoc = await firestore
          .collection('users')
          .doc(credential.user!.uid)
          .get();

      if (!userDoc.exists) {
        throw Exception('User data not found. Please contact support.');
      }

      return User.fromMap({'uid': credential.user!.uid, ...userDoc.data()!});
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw Exception(_getAuthErrorMessage(e.code));
    } catch (e) {
      throw Exception('Sign in failed: ${e.toString()}');
    }
  }

  Future<User> signUpWithEmailAndPassword(
    String email,
    String password,
    String firstName,
    String lastName,
    String username,
    UserRole role,
    DateTime? dateOfBirth,
  ) async {
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase not initialized. Please configure Firebase first.');
    }
    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        throw Exception('Failed to create user: No user returned');
      }

      final user = User(
        uid: credential.user!.uid,
        firstName: firstName,
        lastName: lastName,
        username: username,
        email: email,
        role: role,
        dateOfBirth: dateOfBirth,
        createdAt: DateTime.now().toUtc(),
      );

      try {
        await firestore.collection('users').doc(user.uid).set(user.toMap());
      } catch (e) {
        // If Firestore save fails, delete the auth user to keep data consistent
        try {
          await credential.user!.delete();
        } catch (_) {
          // Ignore deletion errors
        }
        throw Exception('Failed to save user data: ${e.toString()}');
      }

      return user;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw Exception(_getAuthErrorMessage(e.code));
    } catch (e) {
      throw Exception('Sign up failed: ${e.toString()}');
    }
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'weak-password':
        return 'The password is too weak. Please use a stronger password.';
      case 'email-already-in-use':
        return 'This email is already registered. Please sign in instead.';
      case 'invalid-email':
        return 'The email address is invalid. Please check and try again.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'user-not-found':
        return 'No account found with this email. Please sign up first.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This operation is not allowed. Please contact support.';
      default:
        return 'Authentication failed: $code';
    }
  }

  Future<void> signOut() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        await auth.signOut();
      }
    } catch (e) {
      // Firebase not initialized, ignore
    }
  }

  Stream<User?> authStateChanges() {
    try {
      if (Firebase.apps.isEmpty) {
        return Stream.value(null);
      }
      return auth.authStateChanges().asyncMap((firebaseUser) async {
        if (firebaseUser == null) return null;

        try {
          final userDoc = await firestore
              .collection('users')
              .doc(firebaseUser.uid)
              .get();
          if (!userDoc.exists) return null;

          return User.fromMap({'uid': firebaseUser.uid, ...userDoc.data()!});
        } catch (e) {
          return null;
        }
      });
    } catch (e) {
      // If Firebase is not initialized, return a stream with null
      return Stream.value(null);
    }
  }
}
