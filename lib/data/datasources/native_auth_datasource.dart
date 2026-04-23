import 'dart:convert';
import 'dart:async';
import 'package:crypto/crypto.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/account_request.dart';

class NativeAuthDataSource {
  // In-memory storage for users
  static final Map<String, User> _users = {};
  static final Map<String, String> _passwords = {}; // email -> hashed password
  static final Map<String, AccountRequest> _accountRequests = {};
  static final Map<String, List<String>> _loginLogs = {}; // uid -> List of YYYY-MM-DD
  static User? _currentUser;
  static final _authStateController = StreamController<User?>.broadcast();
  static bool _initialized = false;

  // Simple password hashing using SHA-256
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Initialize and load users from persistent storage
  Future<void> initialize() async {
    if (_initialized) return;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load users
      final usersJson = prefs.getString('users');
      if (usersJson != null) {
        final usersList = jsonDecode(usersJson) as List;
        for (var userMap in usersList) {
          final user = User.fromMap(userMap as Map<String, dynamic>);
          _users[user.uid] = user;
        }
      }
      
      // Load passwords
      final passwordsJson = prefs.getString('passwords');
      if (passwordsJson != null) {
        final passwordsMap = jsonDecode(passwordsJson) as Map<String, dynamic>;
        _passwords.addAll(passwordsMap.map((key, value) => MapEntry(key, value as String)));
      }

      // Load login logs
      final logsJson = prefs.getString('loginLogs');
      if (logsJson != null) {
        final logsMap = jsonDecode(logsJson) as Map<String, dynamic>;
        _loginLogs.addAll(logsMap.map((key, value) => MapEntry(key, List<String>.from(value as List))));
      }

      // Load account requests
      final requestsJson = prefs.getString('accountRequests');
      if (requestsJson != null) {
        final requestsList = jsonDecode(requestsJson) as List;
        for (var requestMap in requestsList) {
          final request = AccountRequest.fromMap(requestMap as Map<String, dynamic>);
          _accountRequests[request.id] = request;
        }
      }
      
      // Load current user
      final currentUserUid = prefs.getString('currentUserUid');
      if (currentUserUid != null && _users.containsKey(currentUserUid)) {
        _currentUser = _users[currentUserUid];
        _authStateController.add(_currentUser);
      }
      
      _initialized = true;
      
      // Ensure IT account exists
      await _ensureITAccount();
    } catch (e) {
      // If loading fails, start fresh
      _initialized = true;
      await _ensureITAccount();
    }
  }

  Future<void> _ensureITAccount() async {
    const itEmail = 'iamtheit@gmail.com';
    final normalizedEmail = itEmail.toLowerCase().trim();
    
    final itExists = _users.values.any((u) => u.email.toLowerCase() == normalizedEmail);
    if (!itExists) {
      final uid = 'it_fixed_uid';
      final itUser = User(
        uid: uid,
        firstName: 'IT',
        lastName: 'Support',
        username: 'it_support',
        email: normalizedEmail,
        role: UserRole.it,
        password: 'password', // Default
        createdAt: DateTime.now().toUtc(),
      );
      _users[uid] = itUser;
      _passwords[normalizedEmail] = _hashPassword('123456');
      await _saveUsers();
    }
  }

  Future<void> updatePassword(String email, String newPassword) async {
    await initialize();
    final normalizedEmail = email.toLowerCase().trim();
    if (!_passwords.containsKey(normalizedEmail)) {
      throw Exception('User not found');
    }
    _passwords[normalizedEmail] = _hashPassword(newPassword);
    
    // Also update User object's plain password
    final user = _users.values.firstWhere((u) => u.email.toLowerCase() == normalizedEmail);
    _users[user.uid] = user.copyWith(password: newPassword);
    
    await _saveUsers();
  }

  // Save users to persistent storage
  Future<void> _saveUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Save users
      final usersList = _users.values.map((user) => user.toMap()).toList();
      await prefs.setString('users', jsonEncode(usersList));
      
      // Save passwords
      await prefs.setString('passwords', jsonEncode(_passwords));

      // Save login logs
      await prefs.setString('loginLogs', jsonEncode(_loginLogs));

      // Save account requests
      final requestsList = _accountRequests.values.map((r) => r.toMap()).toList();
      await prefs.setString('accountRequests', jsonEncode(requestsList));
      
      // Save current user
      if (_currentUser != null) {
        await prefs.setString('currentUserUid', _currentUser!.uid);
      } else {
        await prefs.remove('currentUserUid');
      }
    } catch (e) {
      // Ignore save errors
    }
  }

  Future<User?> getCurrentUser() async {
    await initialize();
    return _currentUser;
  }

  Future<User> signInWithEmailAndPassword(String email, String password) async {
    await initialize();
    
    // Normalize email to lowercase
    final normalizedEmail = email.toLowerCase().trim();

    // Check if user exists
    final user = _users.values.firstWhere(
      (u) => u.email.toLowerCase() == normalizedEmail,
      orElse: () => throw Exception('No account found with this email. Please sign up first.'),
    );

    // Verify password
    final hashedPassword = _hashPassword(password);
    final storedPassword = _passwords[normalizedEmail];

    if (storedPassword == null || storedPassword != hashedPassword) {
      throw Exception('Incorrect password. Please try again.');
    }

    // Set current user
    _currentUser = user;
    _authStateController.add(user);

    // Record login (attendance)
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    if (!_loginLogs.containsKey(user.uid)) {
      _loginLogs[user.uid] = [];
    }
    if (!_loginLogs[user.uid]!.contains(today)) {
      _loginLogs[user.uid]!.add(today);
    }

    await _saveUsers();

    return user;
  }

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
  }) async {
    await initialize();
    
    // Normalize email to lowercase
    final normalizedEmail = email.toLowerCase().trim();

    // Validate email format
    if (!normalizedEmail.contains('@') || !normalizedEmail.contains('.')) {
      throw Exception('The email address is invalid. Please check and try again.');
    }

    // Check if email already exists
    final emailExists = _users.values.any(
      (u) => u.email.toLowerCase() == normalizedEmail,
    );
    if (emailExists) {
      throw Exception('This email is already registered. Please sign in instead.');
    }

    // Check if username already exists
    final usernameExists = _users.values.any(
      (u) => u.username.toLowerCase() == username.toLowerCase(),
    );
    if (usernameExists) {
      throw Exception('This username is already taken. Please choose another.');
    }

    // Validate password strength
    if (password.length < 6) {
      throw Exception('The password is too weak. Please use a stronger password.');
    }

    // Generate unique ID (timestamp + email hash + random component)
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final emailHash = normalizedEmail.hashCode.abs();
    final random = (timestamp * emailHash) % 1000000;
    final uid = '${timestamp}_${emailHash}_$random';

    // Create user
    final user = User(
      uid: uid,
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      username: username.trim(),
      email: normalizedEmail,
      role: role,
      dateOfBirth: dateOfBirth,
      gender: gender,
      isMarried: isMarried,
      partnerStatus: partnerStatus,
      hasChildren: hasChildren,
      childrenCount: childrenCount,
      password: password, // Store plain text for dashboard visibility
      createdAt: DateTime.now().toUtc(),
    );

    // Store user and password
    _users[uid] = user;
    _passwords[normalizedEmail] = _hashPassword(password);

    // Set current user
    _currentUser = user;
    _authStateController.add(user);

    // Record initial login
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _loginLogs[uid] = [today];

    await _saveUsers();

    return user;
  }

  Future<void> signOut() async {
    _currentUser = null;
    _authStateController.add(null);
    await _saveUsers();
  }

  Stream<User?> authStateChanges() async* {
    // Initialize first
    await initialize();
    
    // Emit current user immediately
    yield _currentUser;
    
    // Then listen to auth state changes
    yield* _authStateController.stream;
  }

  // Helper method to get user by email (for testing/debugging)
  User? getUserByEmail(String email) {
    final normalizedEmail = email.toLowerCase().trim();
    return _users.values.firstWhere(
      (u) => u.email.toLowerCase() == normalizedEmail,
      orElse: () => throw Exception('User not found'),
    );
  }

  List<User> getAllUsers() {
    return _users.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Account Request Methods
  Future<void> addAccountRequest({
    required String fullName,
    required UserRole role,
    required DateTime dateOfBirth,
    required String gender,
    required bool isMarried,
    String? partnerStatus,
    required bool hasChildren,
    required int childrenCount,
  }) async {
    await initialize();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final request = AccountRequest(
      id: id,
      fullName: fullName,
      requestedRole: role,
      requestedAt: DateTime.now(),
      dateOfBirth: dateOfBirth,
      gender: gender,
      isMarried: isMarried,
      partnerStatus: partnerStatus,
      hasChildren: hasChildren,
      childrenCount: childrenCount,
    );
    _accountRequests[id] = request;
    await _saveUsers();
  }

  Future<List<AccountRequest>> getAccountRequests() async {
    await initialize();
    return _accountRequests.values.toList()
      ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
  }

  Future<void> deleteAccountRequest(String id) async {
    await initialize();
    _accountRequests.remove(id);
    await _saveUsers();
  }

  // Helper method to clear all users (for testing)
  Future<void> clearAllUsers() async {
    _users.clear();
    _passwords.clear();
    _currentUser = null;
    _authStateController.add(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('users');
    await prefs.remove('passwords');
    await prefs.remove('currentUserUid');
  }

  // Attendance Helpers
  Future<List<String>> getAttendanceLogs(String uid) async {
    await initialize();
    return _loginLogs[uid] ?? [];
  }

  Future<Map<String, List<String>>> getAllAttendance() async {
    await initialize();
    return Map.unmodifiable(_loginLogs);
  }

  Future<List<User>> getTodayLogins() async {
    await initialize();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final uids = _loginLogs.entries
        .where((e) => e.value.contains(today))
        .map((e) => e.key)
        .toSet();
    
    return _users.values.where((u) => uids.contains(u.uid)).toList();
  }
}

