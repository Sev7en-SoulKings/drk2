class SubmittedBy {
  final String uid;
  final String name;
  final String email;

  SubmittedBy({
    required this.uid,
    required this.name,
    required this.email,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
    };
  }

  factory SubmittedBy.fromMap(Map<String, dynamic> map) {
    return SubmittedBy(
      uid: map['uid'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
    );
  }
}

class Juice {
  final String name;
  final String arabicName;
  final double brix;
  final double temperature;
  final double viscosity;
  final double ph;

  Juice({
    required this.name,
    required this.arabicName,
    required this.brix,
    required this.temperature,
    required this.viscosity,
    required this.ph,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'arabicName': arabicName,
      'brix': brix,
      'temperature': temperature,
      'viscosity': viscosity,
      'ph': ph,
    };
  }

  factory Juice.fromMap(Map<String, dynamic> map) {
    return Juice(
      name: map['name'] as String,
      arabicName: map['arabicName'] as String,
      brix: (map['brix'] as num).toDouble(),
      temperature: (map['temperature'] as num).toDouble(),
      viscosity: (map['viscosity'] as num).toDouble(),
      ph: (map['ph'] as num).toDouble(),
    );
  }

  Juice copyWith({
    String? name,
    String? arabicName,
    double? brix,
    double? temperature,
    double? viscosity,
    double? ph,
  }) {
    return Juice(
      name: name ?? this.name,
      arabicName: arabicName ?? this.arabicName,
      brix: brix ?? this.brix,
      temperature: temperature ?? this.temperature,
      viscosity: viscosity ?? this.viscosity,
      ph: ph ?? this.ph,
    );
  }
}

class Report {
  final String reportId;
  final SubmittedBy submittedBy;
  final String role; // Always "employee" for reports
  final DateTime submittedAt;
  final DateTime expiresAt; // +30 days from submittedAt
  final String? managerComment;
  final bool managerEmailSent;
  final List<Juice> juices;
  final String? assignedToEmail; // Email of employee this report is assigned to
  final String? assignedByEmail; // Email of manager who assigned this report
  final bool commentReviewedByEmployee; // Employee marked manager comment as done

  Report({
    required this.reportId,
    required this.submittedBy,
    required this.role,
    required this.submittedAt,
    required this.expiresAt,
    this.managerComment,
    this.managerEmailSent = false,
    required this.juices,
    this.assignedToEmail,
    this.assignedByEmail,
    this.commentReviewedByEmployee = false,
  });

  bool get isExpired => DateTime.now().toUtc().isAfter(expiresAt);

  Map<String, dynamic> toMap() {
    return {
      'reportId': reportId,
      'submittedBy': submittedBy.toMap(),
      'role': role,
      'submittedAt': submittedAt.toUtc().toIso8601String(),
      'expiresAt': expiresAt.toUtc().toIso8601String(),
      'managerComment': managerComment,
      'managerEmailSent': managerEmailSent,
      'juices': juices.map((j) => j.toMap()).toList(),
      'assignedToEmail': assignedToEmail,
      'assignedByEmail': assignedByEmail,
      'commentReviewedByEmployee': commentReviewedByEmployee,
    };
  }

  factory Report.fromMap(Map<String, dynamic> map) {
    return Report(
      reportId: map['reportId'] as String,
      submittedBy: SubmittedBy.fromMap(map['submittedBy'] as Map<String, dynamic>),
      role: map['role'] as String,
      submittedAt: DateTime.parse(map['submittedAt'] as String).toUtc(),
      expiresAt: DateTime.parse(map['expiresAt'] as String).toUtc(),
      managerComment: map['managerComment'] as String?,
      managerEmailSent: map['managerEmailSent'] as bool? ?? false,
      juices: (map['juices'] as List)
          .map((j) => Juice.fromMap(j as Map<String, dynamic>))
          .toList(),
      assignedToEmail: map['assignedToEmail'] as String?,
      assignedByEmail: map['assignedByEmail'] as String?,
      commentReviewedByEmployee: map['commentReviewedByEmployee'] as bool? ?? false,
    );
  }

  Report copyWith({
    String? reportId,
    SubmittedBy? submittedBy,
    String? role,
    DateTime? submittedAt,
    DateTime? expiresAt,
    String? managerComment,
    bool? managerEmailSent,
    List<Juice>? juices,
    String? assignedToEmail,
    String? assignedByEmail,
    bool? commentReviewedByEmployee,
  }) {
    return Report(
      reportId: reportId ?? this.reportId,
      submittedBy: submittedBy ?? this.submittedBy,
      role: role ?? this.role,
      submittedAt: submittedAt ?? this.submittedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      managerComment: managerComment ?? this.managerComment,
      managerEmailSent: managerEmailSent ?? this.managerEmailSent,
      juices: juices ?? this.juices,
      assignedToEmail: assignedToEmail ?? this.assignedToEmail,
      assignedByEmail: assignedByEmail ?? this.assignedByEmail,
      commentReviewedByEmployee: commentReviewedByEmployee ?? this.commentReviewedByEmployee,
    );
  }
}
