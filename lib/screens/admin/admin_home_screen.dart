// admin_home_screen.dart
import 'package:flutter/material.dart';
import 'admin_manage_screen.dart';
import 'service_manage_screen.dart';
import 'admin_manage_doctors_screen.dart'; // Import the new page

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
                  MaterialPageRoute(builder: (context) => const AdminManageDoctorsScreen()),
                );
              },
              child: const Text('Manage Doctors'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AdminManageScreen()),
                );
              },
              child: const Text('Manage Admins'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ServiceManageScreen()),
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
