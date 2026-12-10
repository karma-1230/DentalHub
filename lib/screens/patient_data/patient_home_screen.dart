import 'dart:developer';

import 'package:clinic_app1/models/user.dart';
import 'package:clinic_app1/screens/patient_data/reports_screen.dart';
import 'package:clinic_app1/screens/patient_data/services.dart';
import 'package:clinic_app1/widgets/neo_components.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  UserModel? userModel;
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _getUserDetails();
  }

  Future<void> _getUserDetails() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();
      if (!userDoc.exists || userDoc.data() == null) {
        throw StateError('Your profile could not be found.');
      }
      if (mounted) {
        setState(() {
          userModel = UserModel.fromJson(userDoc.data()!);
          _isLoading = false;
        });
      }
    } catch (error) {
      log('Error fetching user details: $error');
      if (mounted) {
        setState(() {
          _loadError = 'Could not load your profile. Pull to retry later.';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final firstName = userModel?.fName.trim();
    return Scaffold(
      appBar: AppBar(title: const Text('DENTAL HUB / PATIENT')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          NeoPageHeader(
            eyebrow: 'Patient portal',
            title: firstName == null || firstName.isEmpty
                ? 'Your care, in reach.'
                : 'Hi, $firstName.',
            subtitle: _loadError ??
                'Book a visit, track appointments, and keep your treatment reports close.',
          ),
          if (_loadError != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _loadError = null;
                });
                _getUserDetails();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry profile load'),
            ),
          ],
          const SizedBox(height: 26),
          const Text(
            'YOUR CARE',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4),
          ),
          const SizedBox(height: 14),
          NeoActionCard(
            title: 'Book an appointment',
            description: 'Choose a clinic service and request a visit.',
            icon: Icons.calendar_month_outlined,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ServiceListScreen(
                  title: 'Choose a service',
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          NeoActionCard(
            title: 'View my reports',
            description: 'Read or export your completed treatment records.',
            icon: Icons.description_outlined,
            color: const Color(0xFFFFD6C7),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReportsScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
