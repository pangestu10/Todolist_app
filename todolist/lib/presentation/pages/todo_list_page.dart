import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:todolist/presentation/providers/todo_provider.dart';
import 'package:todolist/presentation/widgets/todo_item_widget.dart';

class TodoListPage extends ConsumerWidget {
  const TodoListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(todoViewModelProvider);
    final theme = Theme.of(context);

    // Placeholder untuk Logo Aplikasi Anda (Ganti dengan URL/Asset Anda)
    // Menggunakan Icon sebagai fallback cepat
    const Widget appLogo = Icon(Icons.check_box_rounded, size: 28, color: Colors.blueAccent);

    return Scaffold(
      // --- APP BAR YANG LEBIH ELEGAN ---
      appBar: AppBar(
        // Judul dengan Logo
        title: Row(
          children: [
            appLogo,
            const SizedBox(width: 8),
            Text(
              'My Tasks', 
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)
            ),
          ],
        ),
        centerTitle: false, 
        elevation: 0, // Tampilan datar modern
        backgroundColor: theme.scaffoldBackgroundColor, 
        
        // --- SEARCH BAR DAN FILTER ---
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60), // Tinggi untuk search bar
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                // Search Bar yang Lebih Halus
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search your tasks...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12), // Sudut lebih bulat
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: theme.brightness == Brightness.light 
                          ? Colors.grey.shade200 
                          : Colors.grey.shade800,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onChanged: (v) => ref.read(todoViewModelProvider.notifier).setQuery(v),
                  ),
                ),
                const SizedBox(width: 10),
                
                // Tombol Hide Completed
                Container(
                  decoration: BoxDecoration(
                    color: theme.brightness == Brightness.light 
                          ? Colors.grey.shade200 
                          : Colors.grey.shade800,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    tooltip: 'Hide completed',
                    icon: const Icon(Icons.visibility_off_outlined),
                    onPressed: () => ref.read(todoViewModelProvider.notifier).toggleShowCompleted(),
                    color: theme.colorScheme.onSurface,
                  ),
                ),

                const SizedBox(width: 8),
                
                // Tombol Sortir
                Container(
                  decoration: BoxDecoration(
                    color: theme.brightness == Brightness.light 
                          ? Colors.grey.shade200 
                          : Colors.grey.shade800,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: PopupMenuButton<int>(
                    tooltip: 'Sort',
                    onSelected: (v) => ref.read(todoViewModelProvider.notifier).setSort(v),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 0, child: Text('Due date ↑')),
                      PopupMenuItem(value: 1, child: Text('Due date ↓')),
                      PopupMenuItem(value: 2, child: Text('Priority ↑')),
                      PopupMenuItem(value: 3, child: Text('Priority ↓')),
                    ],
                    icon: const Icon(Icons.sort),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      
      // --- BODY ---
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (s) {
          if (s.todos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_turned_in_outlined, size: 80, color: theme.colorScheme.primary.withOpacity(0.6)),
                  const SizedBox(height: 16),
                  Text('Yay! All clear.', style: theme.textTheme.headlineSmall),
                  Text('Time to create a new task.', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
                ],
              ),
            );
          }
          final visible = s.visibleTodos;
          return ListView.separated(
            itemCount: visible.length,
            // Pemisah yang lebih tipis
            separatorBuilder: (_, __) => const Divider(height: 0, thickness: 0.5), 
            itemBuilder: (context, index) {
              final todo = visible[index];
              return Dismissible(
                key: ValueKey(todo.id),
                // Background Dismissible yang dipercantik
                background: Container(
                  color: Colors.green.shade600, 
                  alignment: Alignment.centerLeft, 
                  padding: const EdgeInsets.only(left: 24), 
                  child: const Icon(Icons.check_circle_outline, color: Colors.white, size: 30)
                ),
                secondaryBackground: Container(
                  color: Colors.red.shade600, 
                  alignment: Alignment.centerRight, 
                  padding: const EdgeInsets.only(right: 24), 
                  child: const Icon(Icons.delete_outline, color: Colors.white, size: 30)
                ),
                onDismissed: (direction) async {
                  if (direction == DismissDirection.startToEnd) {
                    await ref.read(todoViewModelProvider.notifier).toggleTodo(todo.id);
                  } else {
                    await ref.read(todoViewModelProvider.notifier).deleteTodo(todo.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Deleted "${todo.title}"'),
                          action: SnackBarAction(
                            label: 'UNDO',
                            onPressed: () => ref.read(todoViewModelProvider.notifier).undoDelete(),
                          ),
                          behavior: SnackBarBehavior.floating, // SnackBar mengambang
                        ),
                      );
                    }
                  }
                },
                // Menggunakan TodoItemWidget asli Anda (title, isCompleted, onToggle, onDelete)
                child: TodoItemWidget(
                  title: todo.title,
                  isCompleted: todo.isCompleted,
                  onToggle: () => ref.read(todoViewModelProvider.notifier).toggleTodo(todo.id),
                  onDelete: () => ref.read(todoViewModelProvider.notifier).deleteTodo(todo.id),
                ),
              );
            },
          );
        },
      ),
      // --- FLOATING ACTION BUTTON ---
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add'),
        tooltip: 'Add New Task',
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        elevation: 6,
        child: const Icon(Icons.add_rounded, size: 30),
      ),
    );
  }
}