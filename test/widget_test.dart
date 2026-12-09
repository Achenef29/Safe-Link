import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safe_link_mobile/app/safe_link_app.dart';
import 'package:safe_link_mobile/core/models/user_role.dart';

void main() {
  testWidgets('SAFE-LINK application starts', (tester) async {
    await tester.pumpWidget(const SafeLinkApp());

    expect(find.text('SAFE-LINK'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsNWidgets(2));
  });

  testWidgets('User can sign in and access survivor dashboard', (tester) async {
    await tester.pumpWidget(const SafeLinkApp());

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'demo@example.com',
    );

    await tester.enterText(
      find.byType(TextFormField).at(1),
      '1234',
    );

    final signInButton = find.widgetWithText(FilledButton, 'Sign in');
    await tester.ensureVisible(signInButton);
    await tester.pumpAndSettle();
    await tester.tap(signInButton);

    await tester.pumpAndSettle();

    expect(find.text('Welcome, Survivor'), findsOneWidget);
    expect(find.text('Find support services'), findsOneWidget);
  });

  testWidgets('User can select case worker role', (tester) async {
    await tester.pumpWidget(const SafeLinkApp());

    await tester.tap(
      find.byType(DropdownButtonFormField<UserRole>),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Case Worker').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'worker@example.com',
    );

    await tester.enterText(
      find.byType(TextFormField).at(1),
      '1234',
    );

    final signInButton = find.widgetWithText(FilledButton, 'Sign in');
    await tester.ensureVisible(signInButton);
    await tester.pumpAndSettle();
    await tester.tap(signInButton);

    await tester.pumpAndSettle();

    expect(find.text('Welcome, Case Worker'), findsOneWidget);
    expect(find.text('Assigned cases'), findsOneWidget);
  });

  testWidgets('User can navigate and sign out', (tester) async {
    await tester.pumpWidget(const SafeLinkApp());

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'demo@example.com',
    );

    await tester.enterText(
      find.byType(TextFormField).at(1),
      '1234',
    );

    final signInButton = find.widgetWithText(FilledButton, 'Sign in');
    await tester.ensureVisible(signInButton);
    await tester.pumpAndSettle();
    await tester.tap(signInButton);

    await tester.pumpAndSettle();

    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();

    expect(find.text('Support services'), findsOneWidget);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });
}
