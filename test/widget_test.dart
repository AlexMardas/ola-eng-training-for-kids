import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeworkforkidsola/main.dart';

void main() {
  testWidgets('Sign in requires login and password', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignInScreen()));
    await tester.ensureVisible(find.text('Let’s go  →'));
    await tester.tap(find.text('Let’s go  →'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your login'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
  });
}
