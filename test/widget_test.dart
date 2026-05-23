import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petpal/main.dart';
import 'package:petpal/models.dart';
import 'package:petpal/services/notification_service.dart';

class _TestNotificationService extends NotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> requestPermissions() async {}

  @override
  Future<void> scheduleReminder(Reminder reminder) async {}
}

void main() {
  Future<void> pumpPetPal(WidgetTester tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      PetPalApp(notificationService: _TestNotificationService(), navigatorKey: navigatorKey),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
  }

  testWidgets('routes from splash to login', (WidgetTester tester) async {
    await pumpPetPal(tester);

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('login screen no longer shows sample accounts', (WidgetTester tester) async {
    await pumpPetPal(tester);

    expect(find.textContaining('Sample accounts:'), findsNothing);
  });

  testWidgets('register validation shows email error first', (WidgetTester tester) async {
    await pumpPetPal(tester);

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'kyle@gmail');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Invalid email format.'), findsOneWidget);
    expect(find.text('Password is required.'), findsNothing);
    expect(find.text('Confirmation is required.'), findsNothing);
  });
}
