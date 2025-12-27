import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Pastikan nama package ini sesuai dengan yang ada di pubspec.yaml Anda
// Jika nama project Anda 'aplication', biarkan. Jika 'heritedge', ganti jadi 'heritedge'.
import 'package:aplication/main.dart'; 

void main() {
  testWidgets('Login Screen smoke test', (WidgetTester tester) async {
    // 1. Jalankan aplikasi HeritEdgeApp (bukan MyApp)
    await tester.pumpWidget(const HeritEdgeApp());

    // 2. Cek apakah Judul 'HeritEdge' muncul
    expect(find.text('HeritEdge'), findsOneWidget);

    // 3. Cek apakah input 'Email' muncul
    expect(find.widgetWithText(TextField, 'Email'), findsOneWidget);

    // 4. Cek apakah tombol 'Masuk' muncul
    expect(find.widgetWithText(ElevatedButton, 'Masuk'), findsOneWidget);
  });
}