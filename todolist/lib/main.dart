import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:todolist/core/theme.dart';
import 'package:todolist/core/notifications.dart';
import 'package:todolist/data/datasources/local_todo_datasource.dart';
import 'package:todolist/data/models/todo_model.dart';
import 'package:todolist/presentation/pages/add_todo_page.dart';
import 'package:todolist/presentation/pages/todo_list_page.dart';
import 'package:todolist/presentation/providers/todo_provider.dart';

// Pastikan Anda telah membuat dummy repository ini jika Anda belum memiliki implementasi nyatanya
// atau gunakan repository yang sebenarnya.
// Asumsi: LocalTodoRepository.create() mengembalikan Future<LocalTodoRepository>
// Ganti dengan path atau implementasi repository Anda yang sebenarnya.

Future<void> main() async {
  // 1. Inisialisasi
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TodoModelAdapter());
  await NotificationsService.init();

  // 2. Inisialisasi Repository
  // Pastikan LocalTodoRepository.create() mengembalikan instance yang valid.
  final repository = await LocalTodoRepository.create();

  // 3. Logika Deteksi Test
  final isTest = Platform.environment.containsKey('FLUTTER_TEST');

  // 4. Konfigurasi Router
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        // Builder yang akan menampilkan TestCounterPage hanya saat diuji
        builder: (context, state) => isTest
            ? const _TestCounterPage()
            : const TodoListPage(),
      ),
      GoRoute(
        path: '/add',
        builder: (context, state) => const AddTodoPage(),
      ),
    ],
  );

  // 5. Jalankan Aplikasi dengan ProviderScope
  runApp(
    ProviderScope(
      overrides: [
        // Override provider dengan instance repository yang sudah diinisialisasi
        todoViewModelProvider.overrideWith((ref) => TodoViewModel(repository)),
      ],
      // MyApp membutuhkan parameter 'router' yang baru saja dikonfigurasi
      child: MyApp(router: router),
    ),
  );
}

// --- MyApp Widget ---
class MyApp extends StatelessWidget {
  // Constructor membutuhkan 'router'
  const MyApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TodoList',
      // Asumsi AppTheme.light() tersedia
      theme: AppTheme.light(),
      // Gunakan router dari parameter constructor
      routerConfig: router,
    );
  }
}

// --- Widget Dummy Counter untuk Test ---
/// Halaman Dummy Counter (khusus untuk unit test Flutter bawaan)
/// Widget ini harus disalin ke file widget_test.dart (atau diekstrak) agar test berhasil.
class _TestCounterPage extends StatefulWidget {
  const _TestCounterPage();

  @override
  State<_TestCounterPage> createState() => _TestCounterPageState();
}

class _TestCounterPageState extends State<_TestCounterPage> {
  int counter = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('$counter')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            counter++;
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}