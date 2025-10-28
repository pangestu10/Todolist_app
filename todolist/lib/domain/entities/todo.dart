class TodoEntity {
  final String id;
  final String title;
  final bool isCompleted;
  final DateTime? dueDate;
  final int? priority; // 1 (high) .. 3 (low)
  final List<String> tags;
  final String? note;

  const TodoEntity({
    required this.id,
    required this.title,
    required this.isCompleted,
    this.dueDate,
    this.priority,
    this.tags = const [],
    this.note,
  });

  TodoEntity copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    DateTime? dueDate,
    int? priority,
    List<String>? tags,
    String? note,
  }) {
    return TodoEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      tags: tags ?? this.tags,
      note: note ?? this.note,
    );
  }
}


