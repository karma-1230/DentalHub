import 'package:clinic_app1/screens/admin/admin_home_screen.dart';
import 'package:clinic_app1/screens/admin/manage_appointments.dart';
import 'package:clinic_app1/screens/doctor_data/doctor_home_screen.dart';
import 'package:clinic_app1/screens/patient_data/my_appoinments.dart';
import 'package:clinic_app1/screens/patient_data/patient_home_screen.dart';
import 'package:clinic_app1/screens/doctor_data/doctor_appointment_screen.dart';
import 'package:clinic_app1/screens/profile_screen.dart';
import 'package:clinic_app1/screens/settings.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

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
  String userName = "User";

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final data = doc.data();
      if (data != null) {
        setState(() {
          isAdmin = data['isAdmin'] ?? false; // Ensure it's a boolean check
          isDoctor =
              data['isDoctor'] ?? false; // Doctor check only if not admin
          userName = data['name'] ?? "User";
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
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

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text("Hello, $userName"),
              accountEmail: null,
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SettingsPage(),
                    ));
              },
            ),
          ],
        ),
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: "Appointments",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
