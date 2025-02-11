import 'package:clinic_app1/screens/doctor_data/doctor_home_screen.dart';
import 'package:clinic_app1/screens/navigation.dart';
import 'package:clinic_app1/screens/patient_data/patient_home_screen.dart';
import 'package:clinic_app1/screens/doctor_data/records_screen.dart';
import 'package:clinic_app1/screens/reports_screen.dart';
import 'package:clinic_app1/screens/auth_screens/sign_in_screen.dart';
import 'package:clinic_app1/screens/auth_screens/sign_up_screen.dart';
import 'package:clinic_app1/screens/settings.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FirebaseAuth.instance.currentUser != null
          ? const NavigationPage()
          : const SignInScreen(),
      routes: {
        '/dHome': (context) => DoctorHomeScreen(),
        '/pHome': (context) => PatientHomeScreen(),
        '/signup': (context) => SignUpScreen(),
        '/signin': (context) => SignInScreen(),
        '/reports': (context) => ReportsScreen(),
        '/records': (context) => RecordsScreen(),
        '/settings': (context) => SettingsPage()
      },
    );
  }
}
