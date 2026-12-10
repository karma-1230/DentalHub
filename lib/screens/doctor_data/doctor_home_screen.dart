import 'dart:developer' as dev_log;
import 'dart:math';

import 'package:clinic_app1/models/user.dart';
import 'package:clinic_app1/screens/doctor_data/records_screen.dart';
import 'package:clinic_app1/widgets/neo_components.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({super.key});

  @override
  State<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen> {
  UserModel? userModel;
  bool _isLoading = true;
  int _completedAppointments = 0;
  String? _loadError;

  final List<String> _dentistFacts = const [
    'Tooth enamel is the hardest substance in the human body.',
    'The average person spends 38 days brushing their teeth in a lifetime.',
    'Flossing daily supports healthy gums.',
    'The first toothbrush with bristles was made in China in 1498.',
    'Your tongue print is as unique as your fingerprint.',
  ];
  late final String _dentistFact =
      _dentistFacts[Random().nextInt(_dentistFacts.length)];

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
      userModel = UserModel.fromJson(userDoc.data()!);
      await _getStatistics(currentUser.uid);
    } catch (error) {
      dev_log.log('Could not load doctor dashboard: $error');
      _loadError = 'Some dashboard information could not be loaded.';
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _getStatistics(String doctorId) async {
    final querySnapshot = await FirebaseFirestore.instance
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .where('status', isEqualTo: 'Completed')
        .get();
    _completedAppointments = querySnapshot.docs.length;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final firstName = userModel?.fName.trim();
    return Scaffold(
      appBar: AppBar(title: const Text('DENTAL HUB / DOCTOR')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          NeoPageHeader(
            eyebrow: 'Doctor workspace',
            title: firstName == null || firstName.isEmpty
                ? 'Your clinic, at a glance.'
                : 'Welcome, Dr. $firstName.',
            subtitle: _loadError ??
                'Review your schedule and keep care moving forward.',
          ),
          const SizedBox(height: 26),
          const Text(
            'WORKSPACE',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4),
          ),
          const SizedBox(height: 14),
          NeoActionCard(
            title: 'Appointment history',
            description: 'Review completed appointments and patient visits.',
            icon: Icons.history,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RecordsScreen()),
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'PRACTICE PULSE',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              NeoStatCard(
                title: 'Completed visits',
                value: _completedAppointments.toString(),
                icon: Icons.event_available_outlined,
              ),
              NeoNotice(
                title: 'Quick fact',
                message: _dentistFact,
                icon: Icons.lightbulb_outline,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
