// create_appointment_screen.dart
// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:clinic_app1/models/service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreateAppointmentScreen extends StatefulWidget {
  final ServiceModel service;

  const CreateAppointmentScreen({super.key, required this.service});

  @override
  _CreateAppointmentScreenState createState() =>
      _CreateAppointmentScreenState();
}

class _CreateAppointmentScreenState extends State<CreateAppointmentScreen> {
  final _appointmentTimeController = TextEditingController();
  late Future<DocumentSnapshot> _doctorData;

  @override
  void initState() {
    super.initState();
    // Fetch doctor details using doctorId from the service
    _doctorData = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.service.doctorId)
        .get();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Appointment'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView( // In case content overflows
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Service Info
              Text(
                'Service: ${widget.service.name}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text('Description: ${widget.service.description}'),
              const SizedBox(height: 10),
              Text('Price: \$${widget.service.price}'),
              const SizedBox(height: 20),
              
              // Doctor Info using pre-fetched _doctorData
              FutureBuilder<DocumentSnapshot>(
                future: _doctorData,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const Center(child: Text('Error fetching doctor info.'));
                  }
                  if (!snapshot.hasData || !snapshot.data!.exists) {
                    return const Center(child: Text('Doctor not assigned.'));
                  }
                  final doctor = snapshot.data!.data() as Map<String, dynamic>;
                  final doctorName = doctor['name'] ?? 'Unknown Doctor';
                  final doctorSpecialty = doctor['specialty'] ?? 'Unknown Specialty';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      Text(
                        'Doctor: $doctorName',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text('Specialty: $doctorSpecialty'),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),

              // Appointment Time Input
              TextField(
                controller: _appointmentTimeController,
                decoration: const InputDecoration(labelText: 'Appointment Time'),
              ),
              const SizedBox(height: 20),

              // Book Appointment Button
              ElevatedButton(
                onPressed: () async {
                  final appointmentTime = _appointmentTimeController.text;
                  if (appointmentTime.isEmpty) return;
                  
                  // Ensure the user is logged in
                  final user = FirebaseAuth.instance.currentUser;
                  if (user == null) return;
                  
                  // Create the appointment, including the user's UID
                  await FirebaseFirestore.instance.collection('appointments').add({
                    'userId': user.uid,
                    'doctorId': widget.service.doctorId,
                    'serviceId': widget.service.id,
                    'appointmentTime': appointmentTime,
                    'status': 'pending',
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Appointment created successfully')),
                  );
                  Navigator.pop(context);
                },
                child: const Text('Book Appointment'),
              ),
              const SizedBox(height: 20),

              // List of Appointments for this Service
              Text(
                'Appointments for ${widget.service.name}:',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('appointments')
                    .where('serviceId', isEqualTo: widget.service.id)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const Center(child: Text('Error fetching appointments.'));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('No appointments yet.'));
                  }
                  final appointments = snapshot.data!.docs;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: appointments.length,
                    itemBuilder: (context, index) {
                      final appointment = appointments[index].data() as Map<String, dynamic>;
                      final appointmentTime = appointment['appointmentTime'] ?? 'Unknown time';
                      final status = appointment['status'] ?? 'Unknown status';
                      return ListTile(
                        title: Text('Time: $appointmentTime'),
                        subtitle: Text('Status: $status'),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
