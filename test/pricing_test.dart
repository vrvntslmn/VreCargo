import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vre_cargo/core/pricing.dart';
import 'package:vre_cargo/screens/calculator_screen.dart';

void main() {
  test('Тариф, доод үнэ, дугуйлалт', () {
    expect(cargoPrice(0.5), 3000);
    expect(cargoPrice(2.5), 6500);
    expect(cargoPrice(1.2345), 3210);
    expect(money(cargoPrice(1000)), '2,600,000 ₮');
  });
  test('Зөвшөөрөхгүй жин', () {
    for (final kg in [-1.0, 0.0, 1000.1, double.nan]) {
      expect(() => cargoPrice(kg), throwsArgumentError);
    }
  });
  testWidgets('Тооцоолуур таслалтай жин авна', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CalculatorScreen())),
    );
    await tester.enterText(find.byType(TextField), '2,5');
    await tester.pump();
    expect(find.text('6,500 ₮'), findsOneWidget);
  });
}
