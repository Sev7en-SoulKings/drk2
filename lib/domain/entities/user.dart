enum UserRole {
  employee,
  manager,
  owner,
  hr,
  it,
}

extension UserRoleExtension on UserRole {
  String get value {
    switch (this) {
      case UserRole.employee:
        return 'employee';
      case UserRole.manager:
        return 'manager';
      case UserRole.owner:
        return 'owner';
      case UserRole.hr:
        return 'hr';
      case UserRole.it:
        return 'it';
    }
  }

  static UserRole fromString(String value) {
    switch (value) {
      case 'employee':
        return UserRole.employee;
      case 'manager':
        return UserRole.manager;
      case 'owner':
        return UserRole.owner;
      case 'hr':
        return UserRole.hr;
      case 'it':
        return UserRole.it;
      default:
        return UserRole.employee;
    }
  }
}

class User {
  final String uid;
  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final UserRole role;
  final DateTime? dateOfBirth;
  final String? gender; // 'man' or 'female'
  final bool isMarried;
  final String? partnerStatus; // 'alive' or 'dead'
  final bool hasChildren;
  final int childrenCount;
  final String? password; // Stored for IT/HR visibility in this study project
  final DateTime createdAt;

  User({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.role,
    this.dateOfBirth,
    this.gender,
    this.isMarried = false,
    this.partnerStatus,
    this.hasChildren = false,
    this.childrenCount = 0,
    this.password,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName';
  String get displayName => fullName;

  int get age {
    if (dateOfBirth == null) return 0;
    final today = DateTime.now();
    int age = today.year - dateOfBirth!.year;
    if (today.month < dateOfBirth!.month || (today.month == dateOfBirth!.month && today.day < dateOfBirth!.day)) {
      age--;
    }
    return age;
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'firstName': firstName,
      'lastName': lastName,
      'username': username,
      'email': email,
      'role': role.value,
      'dateOfBirth': dateOfBirth?.toUtc().toIso8601String(),
      'gender': gender,
      'isMarried': isMarried,
      'partnerStatus': partnerStatus,
      'hasChildren': hasChildren,
      'childrenCount': childrenCount,
      'password': password,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      uid: map['uid'] as String,
      firstName: map['firstName'] as String,
      lastName: map['lastName'] as String,
      username: map['username'] as String,
      email: map['email'] as String,
      role: UserRoleExtension.fromString(map['role'] as String),
      dateOfBirth: map['dateOfBirth'] != null
          ? DateTime.parse(map['dateOfBirth'] as String).toUtc()
          : null,
      gender: map['gender'] as String?,
      isMarried: map['isMarried'] as bool? ?? false,
      partnerStatus: map['partnerStatus'] as String?,
      hasChildren: map['hasChildren'] as bool? ?? false,
      childrenCount: map['childrenCount'] as int? ?? 0,
      password: map['password'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String).toUtc(),
    );
  }

  User copyWith({
    String? uid,
    String? firstName,
    String? lastName,
    String? username,
    String? email,
    UserRole? role,
    DateTime? dateOfBirth,
    String? gender,
    bool? isMarried,
    String? partnerStatus,
    bool? hasChildren,
    int? childrenCount,
    String? password,
    DateTime? createdAt,
  }) {
    return User(
      uid: uid ?? this.uid,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      username: username ?? this.username,
      email: email ?? this.email,
      role: role ?? this.role,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      isMarried: isMarried ?? this.isMarried,
      partnerStatus: partnerStatus ?? this.partnerStatus,
      hasChildren: hasChildren ?? this.hasChildren,
      childrenCount: childrenCount ?? this.childrenCount,
      password: password ?? this.password,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
