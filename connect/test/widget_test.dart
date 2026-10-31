import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connect/main.dart';

void main() {
  testWidgets('Connect app boots on the sign-in screen', (tester) async {
    await tester.pumpWidget(const ConnectApp());
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(Scaffold), findsWidgets);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsWidgets);
  });
}
