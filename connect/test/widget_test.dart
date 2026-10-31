import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connect/main.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ConnectApp());
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> signIn(WidgetTester tester) async {
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'alex@university.edu',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '123123');
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 700));
  }

  testWidgets('app boots on the branded sign-in screen', (tester) async {
    await pumpApp(tester);

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('sign-in validates empty credentials', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Sign in'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  testWidgets('valid sign-in opens the dashboard', (tester) async {
    await pumpApp(tester);
    await signIn(tester);

    expect(find.text('Discover study circles'), findsOneWidget);
    expect(find.text('Browse Groups'), findsOneWidget);
    expect(find.textContaining('Ready for the next'), findsOneWidget);
  });

  testWidgets('dashboard navigation switches between sections', (tester) async {
    await pumpApp(tester);
    await signIn(tester);

    await tester.tap(find.text('Overview'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Your activity snapshot'), findsOneWidget);
    expect(find.text('Department mix'), findsOneWidget);

    await tester.tap(find.text('My Groups'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Your study circles'), findsOneWidget);

    await tester.tap(find.text('Admin Panel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Join requests'), findsOneWidget);
  });

  testWidgets('sign-up screen is reachable from sign-in', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Create an account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Student ID'), findsOneWidget);
  });
}
