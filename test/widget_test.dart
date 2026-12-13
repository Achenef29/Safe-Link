import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safe_link_mobile/app/safe_link_app.dart';
import 'package:safe_link_mobile/core/models/user_role.dart';

Future<void> signInAs(
  WidgetTester tester, {
  UserRole role = UserRole.survivor,
  String email = 'demo@example.com',
}) async {
  await tester.pumpWidget(const SafeLinkApp());

  await tester.enterText(
    find.byType(TextFormField).at(0),
    email,
  );

  await tester.enterText(
    find.byType(TextFormField).at(1),
    '1234',
  );

  if (role != UserRole.survivor) {
    final dropdown = find.byType(DropdownButtonFormField<UserRole>);
    await tester.ensureVisible(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(dropdown);
    await tester.pumpAndSettle();

    await tester.tap(find.text(role.label).last);
    await tester.pumpAndSettle();
  }

  final signInButton = find.widgetWithText(FilledButton, 'Sign in');
  await tester.ensureVisible(signInButton);
  await tester.pumpAndSettle();
  await tester.tap(signInButton);
  await tester.pumpAndSettle();
}

Future<void> scrollToText(
  WidgetTester tester,
  String value,
) async {
  final target = find.text(value);
  if (target.evaluate().isNotEmpty) return;

  await tester.scrollUntilVisible(
    target,
    250,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('SAFE-LINK application starts', (tester) async {
    await tester.pumpWidget(const SafeLinkApp());

    expect(find.text('SAFE-LINK'), findsOneWidget);
    expect(find.text('Demonstration only'), findsOneWidget);
    expect(find.text('Sign in'), findsNWidgets(2));
    expect(find.text('Create account'), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<UserRole>), findsOneWidget);
  });

  testWidgets('User can sign in and access survivor dashboard', (tester) async {
    await signInAs(tester);

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Survivor'), findsOneWidget);

    await scrollToText(tester, 'Find support services');
    expect(find.text('Find support services'), findsOneWidget);
    expect(find.text('My case progress'), findsOneWidget);
  });

  testWidgets('User can select case worker role', (tester) async {
    await signInAs(
      tester,
      role: UserRole.caseWorker,
      email: 'worker@example.com',
    );

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Case Worker'), findsOneWidget);

    await scrollToText(tester, 'Support requests');
    expect(find.text('Assigned cases'), findsOneWidget);
    expect(find.text('Support requests'), findsOneWidget);
  });

  testWidgets('User can navigate and sign out', (tester) async {
    await signInAs(tester);

    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();

    expect(find.text('Support services'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await scrollToText(tester, 'Sign out');

    final signOutButton = find.widgetWithText(
      OutlinedButton,
      'Sign out',
    );

    expect(signOutButton, findsOneWidget);
    await tester.tap(signOutButton);
    await tester.pumpAndSettle();

    expect(find.text('Demonstration only'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });


  testWidgets('Survivor can open accessibility settings', (tester) async {
    await signInAs(tester);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await scrollToText(tester, 'Accessibility');
    await tester.ensureVisible(find.text('Accessibility'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accessibility'));
    await tester.pumpAndSettle();

    expect(find.text('Make it comfortable'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
  });

  testWidgets('Administrator can open system settings', (tester) async {
    await signInAs(
      tester,
      role: UserRole.administrator,
      email: 'admin@example.com',
    );

    await scrollToText(tester, 'System settings');
    await tester.ensureVisible(find.text('System settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('System settings'));
    await tester.pumpAndSettle();

    expect(find.text('Configuration'), findsOneWidget);
    expect(find.text('Demonstration data'), findsOneWidget);
  });
}
