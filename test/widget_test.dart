import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clinic_app1/models/user.dart';
import 'package:clinic_app1/screens/auth_screens/info_screen.dart.dart';
import 'package:clinic_app1/screens/auth_screens/sign_in_screen.dart';
import 'package:clinic_app1/theme/app_theme.dart';
import 'package:clinic_app1/widgets/neo_components.dart';

void main() {
  testWidgets('Action card labels have readable foreground and surface colors',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: NeoActionCard(
            title: 'Manage doctors',
            description: 'Review clinic doctors.',
            icon: Icons.medical_services_outlined,
            onTap: () {},
          ),
        ),
      ),
    );

    final titleFinder = find.text('MANAGE DOCTORS');
    final descriptionFinder = find.text('Review clinic doctors.');
    final card = tester.widget<Container>(
      find
          .ancestor(
            of: titleFinder,
            matching: find.byType(Container),
          )
          .first,
    );

    expect(titleFinder, findsOneWidget);
    expect(descriptionFinder, findsOneWidget);
    expect((card.decoration! as BoxDecoration).color, const Color(0xFFFFFDF7));
    expect(tester.widget<Text>(titleFinder).style?.color, AppTheme.ink);
    expect(
      tester.widget<Text>(descriptionFinder).style?.color,
      AppTheme.ink,
    );
  });

  test('User roles and Firestore dates deserialize independently', () {
    final doctor = UserModel.fromJson({
      'id': 'doctor-1',
      'isDoctor': true,
      'isAdmin': false,
      'createdAt': Timestamp.fromDate(DateTime(2026, 1, 2)),
    });
    final admin = UserModel.fromJson({
      'id': 'admin-1',
      'isDoctor': false,
      'isAdmin': true,
      'createdAt': DateTime(2026, 3, 4),
    });

    expect(doctor.isDoctor, isTrue);
    expect(doctor.isAdmin, isFalse);
    expect(doctor.createdAt, DateTime(2026, 1, 2));
    expect(admin.isDoctor, isFalse);
    expect(admin.isAdmin, isTrue);
    expect(admin.createdAt, DateTime(2026, 3, 4));
  });

  testWidgets('Sign-in screen renders core actions', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SignInScreen()),
    );

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Sign Up Now!'), findsOneWidget);
    expect(find.byTooltip('Show password'), findsOneWidget);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();

    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('Sign-in recovery and registration buttons navigate',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SignInScreen()),
    );

    await tester.ensureVisible(find.text('Forgot Password?'));
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(find.text('PASSWORD RESET'), findsOneWidget);

    await tester.ensureVisible(find.text('BACK TO SIGN IN'));
    await tester.tap(find.text('BACK TO SIGN IN'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sign Up Now!'));
    await tester.tap(find.text('Sign Up Now!'));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('Sign-up details require required personal information',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: InfoScreen()),
    );

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pump();

    expect(find.text('Enter First Name'), findsOneWidget);
    expect(find.text('Enter Last Name'), findsOneWidget);
    expect(find.text('Enter Phone Number'), findsOneWidget);
  });
}
