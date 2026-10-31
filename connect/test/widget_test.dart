import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connect/main.dart';

void main() {
  testWidgets('Connect app boots and renders the dashboard', (tester) async {
    await tester.pumpWidget(const ConnectApp());
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(Scaffold), findsWidgets);
    expect(find.text('Browse Groups'), findsWidgets);
  });
}
