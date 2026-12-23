import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vre_cargo/data/auth_repository.dart';
import 'package:vre_cargo/providers/auth_provider.dart';
import 'package:vre_cargo/screens/auth_screen.dart';

class FakeRepository extends Fake implements AuthRepository {}

void main() {
  testWidgets('Бүртгүүлэх үед нэр гарч, хоосон формыг илгээхгүй', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(FakeRepository()),
        child: const MaterialApp(home: Scaffold(body: AuthScreen())),
      ),
    );
    await tester.tap(find.text('Бүртгүүлэх'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(3));
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.text('Нэрээ оруулна уу'), findsOneWidget);
    expect(find.text('Дор хаяж 6 тэмдэгт оруулна уу'), findsOneWidget);
  });
}
