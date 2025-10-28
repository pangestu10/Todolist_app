import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todolist/data/datasources/local_todo_datasource.dart';
import 'package:todolist/domain/entities/todo.dart';

final todoRepositoryProvider = FutureProvider<LocalTodoRepository>((ref) async {
  return LocalTodoRepository.create();
});

class TodoState {
  final List<TodoEntity> todos; // all
  final String query;
  final bool showCompleted;
  final int? sortBy; // 0 date asc, 1 date desc, 2 priority asc, 3 priority desc
  const TodoState({
    required this.todos,
    this.query = '',
    this.showCompleted = true,
    this.sortBy,
  });

  List<TodoEntity> get visibleTodos {
    Iterable<TodoEntity> list = todos;
    if (!showCompleted) {
      list = list.where((t) => !t.isCompleted);
    }
    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      list = list.where((t) => t.title.toLowerCase().contains(q) || (t.note?.toLowerCase().contains(q) ?? false));
    }
    final l = list.toList();
    switch (sortBy) {
      case 0:
        l.sort((a, b) => (a.dueDate ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(b.dueDate ?? DateTime.fromMillisecondsSinceEpoch(0)));
        break;
      case 1:
        l.sort((a, b) => (b.dueDate ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(a.dueDate ?? DateTime.fromMillisecondsSinceEpoch(0)));
        break;
      case 2:
        l.sort((a, b) => (a.priority ?? 99).compareTo(b.priority ?? 99));
        break;
      case 3:
        l.sort((a, b) => (b.priority ?? -1).compareTo(a.priority ?? -1));
        break;
    }
    return l;
  }

  TodoState copyWith({
    List<TodoEntity>? todos,
    String? query,
    bool? showCompleted,
    int? sortBy,
  }) => TodoState(
        todos: todos ?? this.todos,
        query: query ?? this.query,
        showCompleted: showCompleted ?? this.showCompleted,
        sortBy: sortBy ?? this.sortBy,
      );
}

class TodoViewModel extends StateNotifier<AsyncValue<TodoState>> {
  TodoViewModel(this._repository) : super(const AsyncLoading()) {
    _load();
  }

  final LocalTodoRepository _repository;
  TodoEntity? _lastDeleted;

  Future<void> _load() async {
    try {
      final todos = await _repository.getTodos();
      state = AsyncData(TodoState(todos: todos));
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> addTodo(
    String title, {
    DateTime? dueDate,
    int? priority,
    List<String> tags = const [],
    String? note,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString() + Random().nextInt(9999).toString();
    final newTodo = TodoEntity(
      id: id,
      title: title,
      isCompleted: false,
      dueDate: dueDate,
      priority: priority,
      tags: tags,
      note: note,
    );
    await _repository.addTodo(newTodo);
    await _load();
  }

  Future<void> toggleTodo(String id) async {
    await _repository.toggleTodo(id);
    await _load();
  }

 Future<void> deleteTodo(String id) async {
  TodoEntity? current;
  try {
    current = state.value?.todos.firstWhere((t) => t.id == id);
  } catch (_) {
    current = null;
  }
  _lastDeleted = current;
  await _repository.deleteTodo(id);
  await _load();
}

  Future<void> undoDelete() async {
    final item = _lastDeleted;
    if (item == null) return;
    await _repository.addTodo(item);
    _lastDeleted = null;
    await _load();
  }

  void setQuery(String value) {
    final s = state.value;
    if (s == null) return;
    state = AsyncData(s.copyWith(query: value));
  }

  void toggleShowCompleted() {
    final s = state.value;
    if (s == null) return;
    state = AsyncData(s.copyWith(showCompleted: !s.showCompleted));
  }

  void setSort(int? key) {
    final s = state.value;
    if (s == null) return;
    state = AsyncData(s.copyWith(sortBy: key));
  }
}

final todoViewModelProvider = StateNotifierProvider<TodoViewModel, AsyncValue<TodoState>>((ref) {
  throw UnimplementedError('todoViewModelProvider must be overridden with repository');
});


