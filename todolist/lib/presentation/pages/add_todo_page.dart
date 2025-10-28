import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:todolist/presentation/providers/todo_provider.dart';

class AddTodoPage extends ConsumerStatefulWidget {
  const AddTodoPage({super.key});

  @override
  ConsumerState<AddTodoPage> createState() => _AddTodoPageState();
}

class _AddTodoPageState extends ConsumerState<AddTodoPage> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  DateTime? _dueDate;
  int? _priority;
  final TextEditingController _tagsController = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    _noteController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  // Helper untuk mendapatkan teks prioritas

  // Helper untuk mendapatkan warna prioritas
  Color _getPriorityColor(int? priority) {
    switch (priority) {
      case 1:
        return Colors.red.shade700;
      case 2:
        return Colors.orange.shade700;
      case 3:
        return Colors.green.shade700;
      default:
        return Colors.grey;
    }
  }

  // --- BUILD METHOD ---
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      // AppBar dengan latar belakang transparan (Elegant Scroll)
      appBar: AppBar(
        title: const Text('New Task'),
        centerTitle: false,
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
      ),
      body: SingleChildScrollView( // Tambahkan SingleChildScrollView
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Judul Task (Menggunakan Large Text Field yang lebih menonjol)
            TextField(
              controller: _controller,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              decoration: const InputDecoration(
                hintText: 'Task Title (Wajib)',
                border: InputBorder.none, // Menghilangkan border default
                contentPadding: EdgeInsets.zero,
              ),
              onSubmitted: (_) => _save(),
            ),
            
            const Divider(height: 24), // Pemisah yang elegan

            // Note (Optional)
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: 'Details / Notes',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12), // Sudut lebih bulat
                  borderSide: BorderSide.none, // Hapus border
                ),
                fillColor: theme.brightness == Brightness.light 
                    ? Colors.grey.shade100 
                    : Colors.grey.shade900, // Background color
                filled: true,
              ),
              minLines: 2,
              maxLines: 4,
            ),
            
            const SizedBox(height: 32),

            // --- Bagian Pilihan (Due Date & Priority) ---
            Text('Konfigurasi Task', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            // Due Date Button
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.calendar_today, color: theme.colorScheme.primary),
              title: Text(
                _dueDate == null 
                    ? 'Tentukan Batas Waktu' 
                    : 'Batas Waktu: ${_dueDate!.toLocal().toString().split(' ').first}',
                style: theme.textTheme.titleMedium,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dueDate ?? now,
                  firstDate: now,
                  lastDate: DateTime(now.year + 5),
                );
                if (picked != null) setState(() => _dueDate = picked);
              },
            ),
            
            const Divider(),

            // Priority Dropdown
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.flag, color: _getPriorityColor(_priority)),
              title: Text(
                'Priority',
                style: theme.textTheme.titleMedium,
              ),
              trailing: DropdownButton<int?>(
                value: _priority,
                hint: Text('Select Priority', style: TextStyle(color: _getPriorityColor(null))),
                underline: Container(), // Hapus garis bawah
                style: theme.textTheme.titleMedium?.copyWith(
                  color: _getPriorityColor(_priority),
                  fontWeight: FontWeight.bold
                ),
                items: [
                  DropdownMenuItem(value: 1, child: Text('High', style: TextStyle(color: Colors.red.shade700))),
                  DropdownMenuItem(value: 2, child: Text('Medium', style: TextStyle(color: Colors.orange.shade700))),
                  DropdownMenuItem(value: 3, child: Text('Low', style: TextStyle(color: Colors.green.shade700))),
                ],
                onChanged: (v) => setState(() => _priority = v),
              ),
            ),

            const Divider(),

            // Tags Field
            TextField(
              controller: _tagsController,
              decoration: InputDecoration(
                labelText: 'Tags (pisahkan dengan koma)',
                prefixIcon: const Icon(Icons.label),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: theme.brightness == Brightness.light ? Colors.white : Colors.black12,
              ),
            ),
            
            const SizedBox(height: 40),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_circle_outline),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.0),
                  child: Text('Simpan Task Baru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  backgroundColor: theme.colorScheme.primary, // Warna Primary theme
                ),
              ),
            ),
            const SizedBox(height: 20), // Padding di bagian bawah
          ],
        ),
      ),
    );
  }
  // --- END OF BUILD METHOD ---


  Future<void> _save() async {
    final title = _controller.text.trim();
    if (title.isEmpty) {
      // Tampilkan SnackBar atau dialog jika title kosong
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul task tidak boleh kosong!')),
      );
      return;
    }
    
    final tags = _tagsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    
    // Pastikan Anda memanggil notifier untuk Riverpod 2.0+
    await ref.read(todoViewModelProvider.notifier).addTodo(
      title,
      dueDate: _dueDate,
      priority: _priority,
      tags: tags,
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
    );
    
    if (mounted) context.pop();
  }
}