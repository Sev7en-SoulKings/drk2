import '../../domain/entities/report.dart';

class SubmittedByModel {
  final String uid;
  final String name;
  final String email;

  SubmittedByModel({
    required this.uid,
    required this.name,
    required this.email,
  });

  Map<String, dynamic> toMap() {
    return {'uid': uid, 'name': name, 'email': email};
  }

  factory SubmittedByModel.fromMap(Map<String, dynamic> map) {
    return SubmittedByModel(
      uid: map['uid'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
    );
  }

  SubmittedBy toEntity() {
    return SubmittedBy(uid: uid, name: name, email: email);
  }

  factory SubmittedByModel.fromEntity(SubmittedBy entity) {
    return SubmittedByModel(
      uid: entity.uid,
      name: entity.name,
      email: entity.email,
    );
  }
}

class JuiceModel {
  final String name;
  final String arabicName;
  final double brix;
  final double temperature;
  final double viscosity;
  final double ph;

  JuiceModel({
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

  factory JuiceModel.fromMap(Map<String, dynamic> map) {
    return JuiceModel(
      name: map['name'] as String,
      arabicName: map['arabicName'] as String,
      brix: (map['brix'] as num).toDouble(),
      temperature: (map['temperature'] as num).toDouble(),
      viscosity: (map['viscosity'] as num).toDouble(),
      ph: (map['ph'] as num).toDouble(),
    );
  }

  Juice toEntity() {
    return Juice(
      name: name,
      arabicName: arabicName,
      brix: brix,
      temperature: temperature,
      viscosity: viscosity,
      ph: ph,
    );
  }

  factory JuiceModel.fromEntity(Juice entity) {
    return JuiceModel(
      name: entity.name,
      arabicName: entity.arabicName,
      brix: entity.brix,
      temperature: entity.temperature,
      viscosity: entity.viscosity,
      ph: entity.ph,
    );
  }
}

class ReportModel {
  final String reportId;
  final SubmittedByModel submittedBy;
  final String role;
  final DateTime submittedAt;
  final DateTime expiresAt;
  final String? managerComment;
  final bool managerEmailSent;
  final List<JuiceModel> juices;
  final String? assignedToEmail;
  final String? assignedByEmail;
  final bool commentReviewedByEmployee;

  ReportModel({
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

  factory ReportModel.fromMap(Map<String, dynamic> map) {
    return ReportModel(
      reportId: map['reportId'] as String,
      submittedBy: SubmittedByModel.fromMap(
        map['submittedBy'] as Map<String, dynamic>,
      ),
      role: map['role'] as String,
      submittedAt: DateTime.parse(map['submittedAt'] as String).toUtc(),
      expiresAt: DateTime.parse(map['expiresAt'] as String).toUtc(),
      managerComment: map['managerComment'] as String?,
      managerEmailSent: map['managerEmailSent'] as bool? ?? false,
      juices: (map['juices'] as List)
          .map((e) => JuiceModel.fromMap(e as Map<String, dynamic>))
          .toList(),
      assignedToEmail: map['assignedToEmail'] as String?,
      assignedByEmail: map['assignedByEmail'] as String?,
      commentReviewedByEmployee: map['commentReviewedByEmployee'] as bool? ?? false,
    );
  }

  Report toEntity() {
    return Report(
      reportId: reportId,
      submittedBy: submittedBy.toEntity(),
      role: role,
      submittedAt: submittedAt,
      expiresAt: expiresAt,
      managerComment: managerComment,
      managerEmailSent: managerEmailSent,
      juices: juices.map((j) => j.toEntity()).toList(),
      assignedToEmail: assignedToEmail,
      assignedByEmail: assignedByEmail,
      commentReviewedByEmployee: commentReviewedByEmployee,
    );
  }

  factory ReportModel.fromEntity(Report entity) {
    return ReportModel(
      reportId: entity.reportId,
      submittedBy: SubmittedByModel.fromEntity(entity.submittedBy),
      role: entity.role,
      submittedAt: entity.submittedAt,
      expiresAt: entity.expiresAt,
      managerComment: entity.managerComment,
      managerEmailSent: entity.managerEmailSent,
      juices: entity.juices.map((j) => JuiceModel.fromEntity(j)).toList(),
      assignedToEmail: entity.assignedToEmail,
      assignedByEmail: entity.assignedByEmail,
      commentReviewedByEmployee: entity.commentReviewedByEmployee,
    );
  }

  ReportModel copyWith({
    String? reportId,
    SubmittedByModel? submittedBy,
    String? role,
    DateTime? submittedAt,
    DateTime? expiresAt,
    String? managerComment,
    bool? managerEmailSent,
    List<JuiceModel>? juices,
    String? assignedToEmail,
    String? assignedByEmail,
    bool? commentReviewedByEmployee,
  }) {
    return ReportModel(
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
