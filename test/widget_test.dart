import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:venue_ease/controllers/auth_controller.dart';
import 'package:venue_ease/views/register_view.dart';

class _EmailTakenController extends AuthController {
  @override
  Future<void> registerCustomer({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? profileImagePath,
    String? photoUrl,
  }) async {
    throw FirebaseAuthException(code: 'email-already-in-use');
  }
}

Future<void> _pump(WidgetTester tester, {AuthController? controller}) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(home: RegisterView(authController: controller)),
  );
}

void main() {
  testWidgets('renders default UI', (tester) async {
    await _pump(tester);

    expect(find.text('VenueEase'), findsOneWidget);
    expect(find.text('8 venues ready to book'), findsOneWidget);
    expect(find.text('Halls, rooms and hotel spaces'), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);
    expect(
      find.text('Send booking requests and follow them online.'),
      findsOneWidget,
    );
    expect(find.text('Add profile photo'), findsOneWidget);
    expect(find.text('First name'), findsNWidgets(2)); // label + hint
    expect(find.text('Last name'), findsNWidgets(2));
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('shows inline validation errors on empty submit', (tester) async {
    await _pump(tester);

    await tester.tap(find.text('Create account'));
    await tester.pump();

    expect(find.text('This field is required'), findsNWidgets(4));
  });

  testWidgets('shows invalid email and short password messages', (
    tester,
  ) async {
    await _pump(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Hamza');
    await tester.enterText(fields.at(2), 'ahmed.com');
    await tester.enterText(fields.at(3), '123');
    await tester.tap(find.text('Create account'));
    await tester.pump();

    expect(find.text('This field is required'), findsOneWidget);
    expect(find.text('Please enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
  });

  testWidgets('password visibility toggle changes obscureText', (tester) async {
    await _pump(tester);

    bool obscured() => tester
        .widget<EditableText>(
          find.descendant(
            of: find.byType(TextFormField).at(3),
            matching: find.byType(EditableText),
          ),
        )
        .obscureText;

    expect(obscured(), isTrue);
    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pump();
    expect(obscured(), isFalse);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(obscured(), isTrue);
  });

  testWidgets('tapping photo area opens the options sheet', (tester) async {
    await _pump(tester);

    await tester.tap(find.text('Add profile photo'));
    await tester.pumpAndSettle();

    expect(find.text('Profile photo'), findsOneWidget);
    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Choose from library'), findsOneWidget);
    expect(find.text('Remove photo'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Profile photo'), findsNothing);
  });

  testWidgets('email-already-in-use shows inline error and clears on edit', (
    tester,
  ) async {
    await _pump(tester, controller: _EmailTakenController());

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Hamza');
    await tester.enterText(fields.at(1), 'Barakat');
    await tester.enterText(fields.at(2), 'hamza.barakat@mail.com');
    await tester.enterText(fields.at(3), 'password1');
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('This email is already registered'), findsOneWidget);

    await tester.enterText(fields.at(2), 'other@mail.com');
    await tester.pump();
    expect(find.text('This email is already registered'), findsNothing);
  });
}
