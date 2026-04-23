import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> getCurrentUser();
  Future<User> signInWithEmailAndPassword(String email, String password);
  Future<User> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String username,
    required UserRole role,
    DateTime? dateOfBirth,
    String? gender,
    bool isMarried = false,
    String? partnerStatus,
    bool hasChildren = false,
    int childrenCount = 0,
  });
  Future<void> signOut();
  Stream<User?> authStateChanges();
}
