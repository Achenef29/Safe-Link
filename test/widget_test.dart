import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:safe_link_mobile/app/safe_link_app.dart';
import 'package:safe_link_mobile/core/models/user_role.dart';
import 'package:safe_link_mobile/features/authentication/data/auth_api.dart';

class FakeAuthClient extends http.BaseClient {
  String role;

  FakeAuthClient({this.role = 'survivor'});

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    late Map<String, dynamic> response;

    if (request.url.path == '/auth/otp/request' ||
        request.url.path == '/auth/otp/register') {
      response = {'message': 'Verification code sent.'};
    } else if (request.url.path == '/auth/otp/verify') {
      response = {
        'session': {
          'access_token': 'test-access-token',
          'refresh_token': 'test-refresh-token',
        },
        'user': {
          'id': 'test-user-id',
          'email': 'test@example.com',
          'role': role,
        },
      };
    } else {
      response = {'detail': 'Unexpected test request.'};
    }

    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(response))),
      200,
      headers: {'content-type': 'application/json'},
    );
  }
}

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const SafeLinkApp());
}

Future<void> signInAs(
  WidgetTester tester, {
  String role = 'survivor',
  String email = 'test@example.com',
}) async {
  AuthApi.client = FakeAuthClient(role: role);

  await pumpApp(tester);

  await tester.enterText(
    find.widgetWithText(TextFormField, 'Email address'),
    email,
  );

  await tester.tap(find.text('Send sign-in code'));
  await tester.pumpAndSettle();

  expect(find.text('Verification code'), findsOneWidget);

  await tester.enterText(
    find.widgetWithText(TextFormField, 'Verification code'),
    '123456',
  );

  await tester.tap(find.text('Verify and continue'));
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
  setUp(() {
    AuthApi.client = FakeAuthClient();
  });

  tearDown(() {
    AuthApi.client.close();
    AuthApi.client = http.Client();
    AuthApi.signOut();
  });

  testWidgets('SAFE-LINK opens the new email authentication screen',
      (tester) async {
    await pumpApp(tester);

    expect(find.text('SAFE-LINK'), findsOneWidget);
    expect(find.text('Send sign-in code'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);

    expect(find.text('Demonstration only'), findsNothing);
    expect(find.text('Verification code'), findsNothing);
    expect(find.byType(DropdownButtonFormField<UserRole>), findsNothing);
    expect(find.byType(TextFormField), findsOneWidget);
  });

  testWidgets('User can switch to account registration', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('New public accounts receive Survivor access. '
        'Other roles are assigned through authorized administration.'),
        findsOneWidget);
    expect(find.text('Verification code'), findsNothing);
    expect(find.byType(DropdownButtonFormField<UserRole>), findsNothing);
  });

  testWidgets('Verification requires exactly six digits', (tester) async {
    await pumpApp(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address'),
      'test@example.com',
    );

    await tester.tap(find.text('Send sign-in code'));
    await tester.pumpAndSettle();

    expect(find.text('Verification code'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Verification code'),
      '12345',
    );

    await tester.tap(find.text('Verify and continue'));
    await tester.pumpAndSettle();

    expect(find.text('Enter the six-digit code'), findsOneWidget);
    expect(find.text('SAFE-LINK'), findsOneWidget);
  });

  testWidgets('User can sign in and access survivor dashboard',
      (tester) async {
    await signInAs(tester);

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Survivor'), findsOneWidget);

    await scrollToText(tester, 'Find support services');
    expect(find.text('Find support services'), findsOneWidget);
    expect(find.text('My case progress'), findsOneWidget);
  });

  testWidgets('Backend-provided case worker role opens case dashboard',
      (tester) async {
    await signInAs(
      tester,
      role: 'case_worker',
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

    expect(find.text('SAFE-LINK'), findsOneWidget);
    expect(find.text('Send sign-in code'), findsOneWidget);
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
      role: 'administrator',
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
