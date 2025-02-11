// admin_home_screen.dart
import 'package:clinic_app1/screens/admin/admin_manage_doctors_screen.dart';
import 'package:clinic_app1/screens/admin/manage_appointments.dart';
import 'package:flutter/material.dart';
import 'service_manage_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // New button to manage doctors
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ManageDoctorsPage()),
                );
              },
              child: const Text('Manage Doctors'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ManageAppointmentsScreen()),
                );
              },
              child: const Text('Manage Appointments'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ServiceManageScreen()),
                );
              },
              child: const Text('Manage Services'),
            ),
          ],
        ),
      ),
    );
  }
}
