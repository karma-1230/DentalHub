// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CreateAppointmentScreen extends StatefulWidget {
  final String patientId;

  const CreateAppointmentScreen({super.key, required this.patientId});

  @override
  _CreateAppointmentScreenState createState() => _CreateAppointmentScreenState();
}

class _CreateAppointmentScreenState extends State<CreateAppointmentScreen> {
  final _appointmentTimeController = TextEditingController();
  final _doctorIdController = TextEditingController(); // Assume user enters doctor ID

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Appointment'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _doctorIdController,
              decoration: const InputDecoration(labelText: 'Doctor ID'),
            ),
            TextField(
              controller: _appointmentTimeController,
              decoration: const InputDecoration(labelText: 'Appointment Time'),
            ),
            ElevatedButton(
              onPressed: () async {
                final doctorId = _doctorIdController.text;
                final appointmentTime = _appointmentTimeController.text;

                // Save the appointment to Firestore
                await FirebaseFirestore.instance.collection('appointments').add({
                  'patientId': widget.patientId,
                  'doctorId': doctorId,
                  'status': 'pending', // Set the initial status as 'pending'
                  'appointmentTime': appointmentTime,
                  'patientName': 'John Doe', // You can replace this with actual patient data
                });

                // Show confirmation
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Appointment created successfully')),
                );

                Navigator.pop(context);
              },
              child: const Text('Create Appointment'),
            ),
          ],
        ),
      ),
    );
  }
}
