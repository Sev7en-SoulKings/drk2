import 'user.dart';

enum RequestStatus { pending, approved, rejected }

class AccountRequest {
  final String id;
  final String fullName;
  final UserRole requestedRole;
  final RequestStatus status;
  final DateTime requestedAt;
  
  // Biographical Information
  final DateTime dateOfBirth;
  final String gender; // 'man' or 'female'
  final bool isMarried;
  final String? partnerStatus; // 'alive' or 'dead'
  final bool hasChildren;
  final int childrenCount;

  AccountRequest({
    required this.id,
    required this.fullName,
    required this.requestedRole,
    this.status = RequestStatus.pending,
    required this.requestedAt,
    required this.dateOfBirth,
    required this.gender,
    required this.isMarried,
    this.partnerStatus,
    required this.hasChildren,
    required this.childrenCount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'requestedRole': requestedRole.value,
      'status': status.name,
      'requestedAt': requestedAt.toUtc().toIso8601String(),
      'dateOfBirth': dateOfBirth.toUtc().toIso8601String(),
      'gender': gender,
      'isMarried': isMarried,
      'partnerStatus': partnerStatus,
      'hasChildren': hasChildren,
      'childrenCount': childrenCount,
    };
  }

  factory AccountRequest.fromMap(Map<String, dynamic> map) {
    return AccountRequest(
      id: map['id'] as String,
      fullName: map['fullName'] as String,
      requestedRole: UserRoleExtension.fromString(map['requestedRole'] as String),
      status: RequestStatus.values.byName(map['status'] as String),
      requestedAt: DateTime.parse(map['requestedAt'] as String).toUtc(),
      dateOfBirth: DateTime.parse(map['dateOfBirth'] as String).toUtc(),
      gender: map['gender'] as String,
      isMarried: map['isMarried'] as bool,
      partnerStatus: map['partnerStatus'] as String?,
      hasChildren: map['hasChildren'] as bool,
      childrenCount: map['childrenCount'] as int,
    );
  }

  AccountRequest copyWith({
    String? id,
    String? fullName,
    UserRole? requestedRole,
    RequestStatus? status,
    DateTime? requestedAt,
    DateTime? dateOfBirth,
    String? gender,
    bool? isMarried,
    String? partnerStatus,
    bool? hasChildren,
    int? childrenCount,
  }) {
    return AccountRequest(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      requestedRole: requestedRole ?? this.requestedRole,
      status: status ?? this.status,
      requestedAt: requestedAt ?? this.requestedAt,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      isMarried: isMarried ?? this.isMarried,
      partnerStatus: partnerStatus ?? this.partnerStatus,
      hasChildren: hasChildren ?? this.hasChildren,
      childrenCount: childrenCount ?? this.childrenCount,
    );
  }
}
