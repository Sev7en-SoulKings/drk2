import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/native_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final NativeAuthDataSource _dataSource;

  AuthRepositoryImpl(this._dataSource);

  @override
  Future<User?> getCurrentUser() => _dataSource.getCurrentUser();

  @override
  Future<User> signInWithEmailAndPassword(String email, String password) =>
      _dataSource.signInWithEmailAndPassword(email, password);

  @override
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
  }) =>
      _dataSource.signUpWithEmailAndPassword(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        username: username,
        role: role,
        dateOfBirth: dateOfBirth,
        gender: gender,
        isMarried: isMarried,
        partnerStatus: partnerStatus,
        hasChildren: hasChildren,
        childrenCount: childrenCount,
      );

  @override
  Future<void> signOut() => _dataSource.signOut();

  @override
  Stream<User?> authStateChanges() => _dataSource.authStateChanges();
}
