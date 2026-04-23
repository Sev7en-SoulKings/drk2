import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/datasources/native_auth_datasource.dart';

final authDataSourceProvider = Provider<NativeAuthDataSource>((ref) {
  return NativeAuthDataSource();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authDataSourceProvider));
});

class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AsyncValue.loading()) {
    _init();
  }

  User? get currentUser {
    return state.valueOrNull;
  }

  void _init() {
    // Set initial state to no user immediately
    state = const AsyncValue.data(null);
    
    // Listen to auth state changes
    try {
      _repository.authStateChanges().listen(
        (user) {
          state = AsyncValue.data(user);
        },
        onError: (error, stackTrace) {
          state = AsyncValue.error(error, stackTrace);
        },
      );
    } catch (e) {
      // If there's an error, set state to no user
      state = const AsyncValue.data(null);
    }
  }

  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final user = await _repository.signInWithEmailAndPassword(
        email,
        password,
      );
      state = AsyncValue.data(user);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> signUp({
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
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = await _repository.signUpWithEmailAndPassword(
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
      state = AsyncValue.data(user);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    state = const AsyncValue.data(null);
  }

  Future<void> resetITPassword(String newPassword) async {
    state = const AsyncValue.loading();
    try {
      // Direct call to data source for simplicity in this project's structure
      // though typically this should go through the repository
      final dataSource = NativeAuthDataSource(); 
      await dataSource.updatePassword('iamtheit@gmail.com', newPassword);
      state = const AsyncValue.data(null); // Return to no user state after reset
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      rethrow;
    }
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<User?>>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});

final allUsersProvider = FutureProvider<List<User>>((ref) async {
  final dataSource = ref.watch(authDataSourceProvider);
  await dataSource.initialize();
  return dataSource.getAllUsers();
});

final todayLoginsProvider = FutureProvider<List<User>>((ref) async {
  final dataSource = ref.watch(authDataSourceProvider);
  return dataSource.getTodayLogins();
});

final allAttendanceProvider = FutureProvider<Map<String, List<String>>>((ref) async {
  final dataSource = ref.watch(authDataSourceProvider);
  return dataSource.getAllAttendance();
});
