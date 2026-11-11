// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kalkulator_berbayar/main.dart';

void main() {
  testWidgets('shows QRIS payment before displaying the result', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('7'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('1'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();

    expect(find.text('Scan QRIS (Rp 500)'), findsOneWidget);
    expect(find.byIcon(Icons.qr_code_2), findsOneWidget);
    expect(find.text('Simulasikan Bayar Berhasil'), findsOneWidget);
    expect(find.text('= 8'), findsNothing);

    await tester.tap(find.text('Simulasikan Bayar Berhasil'));
    await tester.pumpAndSettle();

    expect(find.text('= 8'), findsOneWidget);
  });

  testWidgets('does not display a result when QRIS dialog is dismissed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('1'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('1'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('Scan QRIS (Rp 500)'), findsNothing);
    expect(find.text('= 2'), findsNothing);
  });
}
