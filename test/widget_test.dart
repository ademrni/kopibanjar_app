// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kopibanjar_app/main.dart';

void main() {
  testWidgets('Aplikasi Kopi Banjar dapat dibangun', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(MyApp), findsOneWidget);
  });

  testWidgets('Menu dan pesanan tersinkron saat menambah item', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MainNavigationPage()));

    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Tambah').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Kopi Susu Gula Aren Banua'), findsOneWidget);
    expect(find.text('Total: Rp 18.000'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Belum Ada Pesanan Aktif'), findsOneWidget);
  });
}
