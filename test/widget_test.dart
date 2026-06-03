import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:find_pet/screens/splash_screen.dart';

void main() {
  testWidgets('El splash muestra la marca', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    expect(find.text('FIND PET'), findsOneWidget);
  });
}
