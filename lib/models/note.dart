class Note {
  final int? id;
  final int userId;
  final String title;
  final String content;
  final String? attachmentPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Note({
    this.id,
    required this.userId,
    required this.title,
    required this.content,
    this.attachmentPath,
    required this.createdAt,
    required this.updatedAt,
  });

  Note copyWith({
    int? id,
    String? title,
    String? content,
    Object? attachmentPath = _unset,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      userId: userId,
      title: title ?? this.title,
      content: content ?? this.content,
      attachmentPath:
          identical(attachmentPath, _unset) ? this.attachmentPath : attachmentPath as String?,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'content': content,
      'attachment_path': attachmentPath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Note.fromMap(Map<String, Object?> map) {
    return Note(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      title: map['title'] as String,
      content: map['content'] as String,
      attachmentPath: map['attachment_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

const Object _unset = Object();
