import 'user.dart';

enum RequestStatus { pending, approved, rejected }

class AccountRequest {
  final String id;
  final String fullName;
  final UserRole requestedRole;
  final RequestStatus status;
  final DateTime requestedAt;
  final DateTime dateOfBirth;

  AccountRequest({
    required this.id,
    required this.fullName,
    required this.requestedRole,
    this.status = RequestStatus.pending,
    required this.requestedAt,
    required this.dateOfBirth,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'requestedRole': requestedRole.value,
      'status': status.name,
      'requestedAt': requestedAt.toUtc().toIso8601String(),
      'dateOfBirth': dateOfBirth.toUtc().toIso8601String(),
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
    );
  }

  AccountRequest copyWith({
    String? id,
    String? fullName,
    UserRole? requestedRole,
    RequestStatus? status,
    DateTime? requestedAt,
    DateTime? dateOfBirth,
  }) {
    return AccountRequest(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      requestedRole: requestedRole ?? this.requestedRole,
      status: status ?? this.status,
      requestedAt: requestedAt ?? this.requestedAt,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    );
  }
}
