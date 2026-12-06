import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeworkforkidsola/main.dart';

void main() {
  for (final entry in <String, String>{
    'en': 'Welcome back',
    'pl': 'Witaj ponownie',
    'ru': 'С возвращением!',
    'uk': 'З поверненням!',
  }.entries) {
    testWidgets('sign in uses ${entry.key} translations', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(entry.key),
          supportedLocales: const [
            Locale('en'),
            Locale('pl'),
            Locale('ru'),
            Locale('uk'),
          ],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const SignInScreen(),
        ),
      );
      expect(find.text(entry.value), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
