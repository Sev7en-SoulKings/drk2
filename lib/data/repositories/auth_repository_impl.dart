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
  }) =>
      _dataSource.signUpWithEmailAndPassword(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        username: username,
        role: role,
        dateOfBirth: dateOfBirth,
      );

  @override
  Future<void> signOut() => _dataSource.signOut();

  @override
  Stream<User?> authStateChanges() => _dataSource.authStateChanges();
}
