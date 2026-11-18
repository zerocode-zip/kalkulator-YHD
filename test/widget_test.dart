import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kalkulator_berbayar/main.dart';

void main() {
  testWidgets('calculates chained operations and displays the result', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('7'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('1'));
    await tester.tap(find.text('×'));
    await tester.tap(find.text('2'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();

    expect(find.text('Scan QRIS (Rp 500)'), findsOneWidget);
    expect(find.byIcon(Icons.qr_code_2), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('calculator-result'))).data,
      ' ',
    );
    await tester.tap(find.text('Simulasikan Bayar Berhasil'));
    await tester.pumpAndSettle();

    expect(find.text('7 + 1 × 2'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('calculator-result'))).data,
      '9',
    );
  });

  testWidgets('supports decimal, sign toggle, and percentage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('8'));
    await tester.tap(find.text('±'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();
    expect(find.text('Scan QRIS (Rp 500)'), findsOneWidget);
    await tester.tap(find.text('Simulasikan Bayar Berhasil'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('calculator-result'))).data,
      '-8',
    );

    await tester.tap(find.text('C'));
    await tester.tap(find.text('1'));
    await tester.tap(find.text('.'));
    await tester.tap(find.text('5'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('5'));
    await tester.tap(find.text('%'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();
    expect(find.text('Scan QRIS (Rp 500)'), findsOneWidget);
    await tester.tap(find.text('Simulasikan Bayar Berhasil'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const ValueKey('calculator-result'))).data,
      '1.55',
    );
  });

  testWidgets('shows completed calculations in history', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('4'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('6'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();

    expect(find.text('Scan QRIS (Rp 500)'), findsOneWidget);
    await tester.tap(find.text('Simulasikan Bayar Berhasil'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('History'));
    await tester.pumpAndSettle();

    expect(find.text('History'), findsOneWidget);
    expect(find.text('4 + 6'), findsNWidgets(2));
    expect(find.text('= 10'), findsOneWidget);
  });

  testWidgets('does not request payment for an empty expression', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('='));
    await tester.pumpAndSettle();

    expect(find.text('Scan QRIS (Rp 500)'), findsNothing);
    expect(find.byIcon(Icons.qr_code_2), findsNothing);
  });

  testWidgets('does not show result or add history if payment is dismissed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('1'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('1'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();

    expect(find.text('Scan QRIS (Rp 500)'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const ValueKey('calculator-result'))).data,
      ' ',
    );
    await tester.tap(find.byTooltip('History'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada perhitungan'), findsOneWidget);
  });
}
