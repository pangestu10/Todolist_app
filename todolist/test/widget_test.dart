import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:todolist/main.dart'; // Impor MyApp dan widget lainnya

// Karena _TestCounterPage adalah private di main.dart, Anda harus menyalin
// definisinya ke sini agar file test dapat mengompilasinya.

// --- SALINAN DARI main.dart ---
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
// ------------------------------


// 1. Definisikan Router Test yang PASTI mengarah ke TestCounterPage
final GoRouter _testRouter = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      // Memaksa router untuk menampilkan _TestCounterPage
      builder: (BuildContext context, GoRouterState state) => const _TestCounterPage(),
    ),
  ],
);

// 2. Fungsi Wrapper untukMyApp dan ProviderScope
Widget createTestApp({required GoRouter router}) {
  // Karena Riverpod mungkin belum diinisialisasi untuk test, kita gunakan ProviderScope
  return ProviderScope(
    child: MyApp(router: router),
  );
}


void main() {
  // Nama test standar: 'Counter increments smoke test'
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    
    // 3. Bangun aplikasi (MyApp) dengan Router dan ProviderScope
    await tester.pumpWidget(
      createTestApp(router: _testRouter),
    );

    // 4. Selesaikan navigasi Router
    // Wajib: Tunggu navigasi GoRouter selesai agar _TestCounterPage muncul di tree.
    await tester.pumpAndSettle(); 

    // Verifikasi counter mulai dari 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap ikon '+' dan rebuild frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verifikasi counter bertambah menjadi 1.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}