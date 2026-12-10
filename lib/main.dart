import 'package:clinic_app1/firebase_options.dart';
import 'package:clinic_app1/screens/doctor_data/doctor_home_screen.dart';
import 'package:clinic_app1/screens/navigation.dart';
import 'package:clinic_app1/screens/patient_data/patient_home_screen.dart';
import 'package:clinic_app1/screens/doctor_data/records_screen.dart';
import 'package:clinic_app1/screens/auth_screens/sign_in_screen.dart';
import 'package:clinic_app1/screens/profile/settings.dart';
import 'package:clinic_app1/theme/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

const _useFirebaseEmulators = bool.fromEnvironment('USE_FIREBASE_EMULATORS');

const _emulatorFirebaseOptions = FirebaseOptions(
  apiKey: 'fake-api-key',
  appId: '1:1234567890:web:0123456789abcdef012345',
  messagingSenderId: '1234567890',
  projectId: 'demo-clinic-hub',
  authDomain: 'demo-clinic-hub.firebaseapp.com',
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: _useFirebaseEmulators
        ? _emulatorFirebaseOptions
        : DefaultFirebaseOptions.currentPlatform,
  );
  if (_useFirebaseEmulators) {
    FirebaseAuth.instance.useAuthEmulator('127.0.0.1', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('127.0.0.1', 8080);
    FirebaseFunctions.instance.useFunctionsEmulator('127.0.0.1', 5001);
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dental Hub',
      theme: AppTheme.light,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.data != null
              ? const NavigationPage()
              : const SignInScreen();
        },
      ),
      routes: {
        '/dHome': (context) => DoctorHomeScreen(),
        '/pHome': (context) => PatientHomeScreen(),
        '/signin': (context) => SignInScreen(),
        '/records': (context) => RecordsScreen(),
        '/settings': (context) => SettingsPage()
      },
    );
  }
}
