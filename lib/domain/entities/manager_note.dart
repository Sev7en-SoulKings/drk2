class ManagerNote {
  final String id;
  final String fromHigher;
  final String message;
  final DateTime sentAt;

  ManagerNote({
    required this.id,
    required this.fromHigher,
    required this.message,
    required this.sentAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fromHigher': fromHigher,
      'message': message,
      'sentAt': sentAt.toIso8601String(),
    };
  }

  factory ManagerNote.fromMap(Map<String, dynamic> map) {
    return ManagerNote(
      id: map['id'] as String? ?? '',
      fromHigher: map['fromHigher'] as String,
      message: map['message'] as String,
      sentAt: DateTime.parse(map['sentAt'] as String),
    );
  }

  ManagerNote copyWith({
    String? id,
    String? fromHigher,
    String? message,
    DateTime? sentAt,
  }) {
    return ManagerNote(
      id: id ?? this.id,
      fromHigher: fromHigher ?? this.fromHigher,
      message: message ?? this.message,
      sentAt: sentAt ?? this.sentAt,
    );
  }
}

