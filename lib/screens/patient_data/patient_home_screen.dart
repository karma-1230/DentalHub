// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clinic_app1/models/user.dart';
import 'package:clinic_app1/screens/reports_screen.dart';
import 'appointment_screen.dart';


class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  _PatientHomeScreenState createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  UserModel? userModel;
  String? assignedDoctorId;
  bool _isLoading = true;  // State to manage loading

  @override
  void initState() {
    super.initState();
    _getUserDetails();
  }

  Future<void> _getUserDetails() async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      log("No user is currently logged in.");
      return;
    }

    log("Fetching user details for: ${currentUser.uid}");
    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
      if (userDoc.exists) {
        setState(() {
          userModel = UserModel.fromJson(userDoc.data()!);
          assignedDoctorId = userDoc.data()?['assignedDoctorId'] as String?;
          _isLoading = false;  // Data fetched, stop loading
        });

        log("User details fetched: ${userModel?.toJson()}");
      } else {
        log("User document does not exist in Firestore.");
      }
    } catch (e) {
      log("Error fetching user document: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Patient Home'), centerTitle: true),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Home'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/signin');
            },
          ),
        ],
      ),
      body: _buildPatientHome(),
    );
  }

  Widget _buildPatientHome() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          _buildCard('View My Reports', Icons.document_scanner, () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ReportsScreen()))),
          _buildCard('Book Appointments', Icons.book_online, _navigateToAppointments),
          _buildCard('Track My Health Metrics', Icons.health_and_safety, _showHealthMetricsDialog),
        ],
      ),
    );
  }

  Widget _buildCard(String title, IconData icon, VoidCallback onTap) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, size: 40),
        title: Text(title, style: const TextStyle(fontSize: 18)),
        trailing: const Icon(Icons.arrow_forward_ios),
      ),
    );
  }

  void _navigateToAppointments() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ServiceListScreen(),
      ),
    );
  }

  void _showHealthMetricsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Health Metrics'),
        content: const Text('This feature will be available soon.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }
}
