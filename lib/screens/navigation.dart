import 'package:clinic_app1/screens/admin/admin_home_screen.dart';
import 'package:clinic_app1/screens/admin/manage_appointments.dart';
import 'package:clinic_app1/screens/doctor_data/doctor_home_screen.dart';
import 'package:clinic_app1/screens/patient_data/my_appoinments.dart';
import 'package:clinic_app1/screens/patient_data/patient_home_screen.dart';
import 'package:clinic_app1/screens/doctor_data/doctor_appointment_screen.dart';
import 'package:clinic_app1/screens/profile/profile_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:clinic_app1/theme/app_theme.dart';

class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key});

  @override
  _NavigationPageState createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  int _currentIndex = 0;
  bool _isLoading = true;
  bool isDoctor = false;
  bool isAdmin = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        setState(() {
          _loadError = 'Sign in to load your clinic role.';
          _isLoading = false;
        });
      }
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final data = doc.data();
      if (data == null) {
        throw StateError('Account profile is missing.');
      }
      if (mounted) {
        setState(() {
          isAdmin = data['isAdmin'] == true;
          isDoctor = !isAdmin && data['isDoctor'] == true;
          _loadError = null;
          _isLoading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadError = 'Could not load your account role: $error';
          _isLoading = false;
        });
      }
    }
  }

  List<Widget> get _pages {
    return [
      // Determine the correct home screen based on role
      if (isAdmin)
        const AdminHomeScreen()
      else if (isDoctor)
        const DoctorHomeScreen()
      else
        const PatientHomeScreen(),

      // Appointment screen: use DoctorAppointmentScreen for doctors, ServiceListScreen for patients.
      if (isDoctor)
        const DoctorAppointmentScreen()
      else if (isAdmin)
        ManageAppointmentsScreen()
      else
        const PatientAppointmentsScreen(),

      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_loadError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_loadError!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isLoading = true;
                      _loadError = null;
                    });
                    _loadUserRole();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('RETRY'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      // The selected page will provide its own background (gradient, white container, etc.)
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: AppTheme.ink,
          indicatorColor: AppTheme.signal,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected)
                  ? AppTheme.signal
                  : AppTheme.paper,
              fontWeight: FontWeight.w800,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? AppTheme.ink
                  : AppTheme.paper,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (i) => setState(() => _currentIndex = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Visits',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
