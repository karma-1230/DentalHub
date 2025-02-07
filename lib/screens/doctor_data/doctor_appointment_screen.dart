// doctor_appointment_screen.dart
// ignore_for_file: use_build_context_synchronously

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DoctorAppointmentScreen extends StatefulWidget {
  const DoctorAppointmentScreen({super.key});

  @override
  _DoctorAppointmentScreenState createState() =>
      _DoctorAppointmentScreenState();
}

class _DoctorAppointmentScreenState extends State<DoctorAppointmentScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late String _doctorId;

  @override
  void initState() {
    super.initState();
    final user = _auth.currentUser;
    if (user != null) {
      _doctorId = user.uid;
    }
  }

  Future<void> _acceptAppointment(String appointmentId) async {
    try {
      await FirebaseFirestore.instance.collection('appointments').doc(appointmentId).update({
        'status': 'accepted',
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment accepted')),
      );
    } catch (e) {
      log('Error accepting appointment: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error accepting appointment')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Appointments'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('appointments')
                  .where('doctorId', isEqualTo: _doctorId)
                  .where('status', isEqualTo: 'pending')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final appointments = snapshot.data?.docs ?? [];
                if (appointments.isEmpty) {
                  return const Center(child: Text('No pending appointments.'));
                }
                return ListView.builder(
                  itemCount: appointments.length,
                  itemBuilder: (context, index) {
                    final appointmentData = appointments[index].data() as Map<String, dynamic>;
                    final appointmentId = appointments[index].id;
                    final appointmentTime = appointmentData['appointmentTime'] ?? 'Unknown time';
                    final status = appointmentData['status'] ?? 'pending';

                    return ListTile(
                      title: Text('Time: $appointmentTime'),
                      subtitle: Text('Status: $status'),
                      trailing: ElevatedButton(
                        onPressed: () => _acceptAppointment(appointmentId),
                        child: const Text('Accept'),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('services').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final services = snapshot.data?.docs ?? [];
                if (services.isEmpty) {
                  return const Center(child: Text('No services available.'));
                }
                return ListView.builder(
                  itemCount: services.length,
                  itemBuilder: (context, index) {
                    final serviceData = services[index].data() as Map<String, dynamic>;
                    final serviceName = serviceData['name'] ?? 'Unknown Service';
                    final serviceDesc = serviceData['description'] ?? '';
                    final servicePrice = serviceData['price'] ?? '0';
                    return ListTile(
                      title: Text(serviceName),
                      subtitle: Text('$serviceDesc - \$${servicePrice.toString()}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

