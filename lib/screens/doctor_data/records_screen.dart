// ignore_for_file: unrelated_type_equality_checks, library_private_types_in_public_api
import 'dart:developer';
import 'package:clinic_app1/models/patient.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  _RecordsScreenState createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  List<Map<String, dynamic>> patientsWithServices =
      []; // Stores patients with service names
  bool isLoading = true;
  @override
  void initState() {
    super.initState();
    _fetchPatientsForDoctor();
  }

  // Fetch patients with accepted appointments and service names
  Future<void> _fetchPatientsForDoctor() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      log('No doctor is logged in');
      return;
    }

    log('Current doctor: ${currentUser.uid}');
    try {
      // Query appointments where the doctorId matches the logged-in user and status is "Accepted"
      final querySnapshot = await FirebaseFirestore.instance
          .collection('appointments')
          .where('doctorId', isEqualTo: currentUser.uid)
          .where('status', isEqualTo: 'Accepted')
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        List<Map<String, dynamic>> fetchedPatients = [];

        for (var doc in querySnapshot.docs) {
          final appointmentData = doc.data();
          final patientId = appointmentData['userId'];
          final serviceId = appointmentData['serviceId'];

          // Fetch patient details
          final patientDoc = await FirebaseFirestore.instance
              .collection(
                  'users') // Ensure your Firestore has a 'patients' collection
              .doc(patientId)
              .get();

          // Fetch service name
          final serviceDoc = await FirebaseFirestore.instance
              .collection('services')
              .doc(serviceId)
              .get();

          if (patientDoc.exists && serviceDoc.exists) {
            fetchedPatients.add({
              'patient': PatientModel.fromJson(patientDoc.data()!),
              'serviceName': serviceDoc.data()?['name'] ?? 'Unknown Service',
            });
          }
        }

        setState(() {
          patientsWithServices = fetchedPatients;
          isLoading = false;
        });

        log('Patients retrieved: ${patientsWithServices.length}');
      } else {
        log('No accepted appointments found for this doctor');
      }
    } catch (e) {
      log('Error fetching patients: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Patient Records"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Assigned Patients:',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  patientsWithServices.isEmpty
                      ? Text("No Patients under your care at the moment")
                      : _buildPatientsList(),
                ],
              ),
            ),
    );
  }

  // Display the list of patients assigned to the doctor along with service name
  Widget _buildPatientsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: patientsWithServices.length,
      itemBuilder: (context, index) {
        final patientData = patientsWithServices[index];
        final patient = patientData['patient'] as PatientModel;
        final serviceName = patientData['serviceName'];

        return Card(
          elevation: 5,
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            title: Text(
              patient.fullName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Service: $serviceName',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        );
      },
    );
  }
}
