import 'package:hive/hive.dart';
import 'package:todolist/domain/entities/todo.dart';

part 'todo_model.g.dart';

@HiveType(typeId: 1)
class TodoModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  bool isCompleted;

  @HiveField(3)
  DateTime? dueDate;

  @HiveField(4)
  int? priority;

  @HiveField(5)
  List<String> tags;

  @HiveField(6)
  String? note;

  TodoModel({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.dueDate,
    this.priority,
    List<String>? tags,
    this.note,
  }) : tags = tags ?? <String>[];

  factory TodoModel.fromEntity(TodoEntity entity) {
    return TodoModel(
      id: entity.id,
      title: entity.title,
      isCompleted: entity.isCompleted,
      dueDate: entity.dueDate,
      priority: entity.priority,
      tags: List<String>.from(entity.tags),
      note: entity.note,
    );
  }

  TodoEntity toEntity() => TodoEntity(
        id: id,
        title: title,
        isCompleted: isCompleted,
        dueDate: dueDate,
        priority: priority,
        tags: tags,
        note: note,
      );
}


