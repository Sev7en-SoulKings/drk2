class Comment {
  final String id;
  final String reportId;
  final String authorId;
  final String authorEmail;
  final String content;
  final DateTime createdAt;
  final bool isManagerOnly; // If true, only manager can see this comment

  Comment({
    required this.id,
    required this.reportId,
    required this.authorId,
    required this.authorEmail,
    required this.content,
    required this.createdAt,
    this.isManagerOnly = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reportId': reportId,
      'authorId': authorId,
      'authorEmail': authorEmail,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'isManagerOnly': isManagerOnly,
    };
  }

  factory Comment.fromMap(Map<String, dynamic> map) {
    return Comment(
      id: map['id'] as String,
      reportId: map['reportId'] as String,
      authorId: map['authorId'] as String,
      authorEmail: map['authorEmail'] as String,
      content: map['content'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      isManagerOnly: map['isManagerOnly'] as bool? ?? false,
    );
  }

  Comment copyWith({
    String? id,
    String? reportId,
    String? authorId,
    String? authorEmail,
    String? content,
    DateTime? createdAt,
    bool? isManagerOnly,
  }) {
    return Comment(
      id: id ?? this.id,
      reportId: reportId ?? this.reportId,
      authorId: authorId ?? this.authorId,
      authorEmail: authorEmail ?? this.authorEmail,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      isManagerOnly: isManagerOnly ?? this.isManagerOnly,
    );
  }
}

