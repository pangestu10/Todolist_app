import 'package:hive/hive.dart';
import 'package:todolist/core/constants.dart';
import 'package:todolist/data/models/todo_model.dart';
import 'package:todolist/data/repositories/todo_repository.dart';
import 'package:todolist/domain/entities/todo.dart';

class LocalTodoRepository implements TodoRepository {
  LocalTodoRepository(this._box);

  final Box<TodoModel> _box;

  @override
  Future<void> addTodo(TodoEntity todo) async {
    await _box.put(todo.id, TodoModel.fromEntity(todo));
  }

  @override
  Future<void> deleteTodo(String id) async {
    await _box.delete(id);
  }

  @override
  Future<List<TodoEntity>> getTodos() async {
    return _box.values.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> toggleTodo(String id) async {
    final model = _box.get(id);
    if (model == null) return;
    model.isCompleted = !model.isCompleted;
    await _box.put(id, model);
  }

  static Future<LocalTodoRepository> create() async {
    final box = await Hive.openBox<TodoModel>(AppConstants.hiveBoxTodos);
    return LocalTodoRepository(box);
  }
}


