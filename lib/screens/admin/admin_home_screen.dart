import 'package:clinic_app1/screens/admin/admin_manage_doctors_screen.dart';
import 'package:clinic_app1/screens/admin/service_manage_screen.dart';
import 'package:clinic_app1/widgets/neo_components.dart';
import 'package:flutter/material.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DENTAL HUB / ADMIN')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const NeoPageHeader(
            eyebrow: 'Control desk',
            title: 'Run the clinic.',
            subtitle: 'Keep your team, services, and operations in sync.',
          ),
          const SizedBox(height: 26),
          const Text(
            'ADMIN TOOLS',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4),
          ),
          const SizedBox(height: 14),
          NeoActionCard(
            title: 'Manage doctors',
            description: 'Add, review, deactivate, or reactivate clinic doctors.',
            icon: Icons.medical_services_outlined,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ManageDoctorsPage(),
              ),
            ),
          ),
          const SizedBox(height: 14),
          NeoActionCard(
            title: 'Manage services',
            description: 'Update the services and pricing patients can book.',
            icon: Icons.health_and_safety_outlined,
            color: const Color(0xFFFFD6C7),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ServiceManageScreen(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
