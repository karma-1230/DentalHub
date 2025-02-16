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
  List<Map<String, dynamic>> patientsWithServices = [];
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
      setState(() {
        isLoading = false;
      });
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
              .collection('users')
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
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      log('Error fetching patients: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  // Display the list of patients assigned to the doctor along with service name
  Widget _buildPatientsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(),
      itemCount: patientsWithServices.length,
      itemBuilder: (context, index) {
        final patientData = patientsWithServices[index];
        final patient = patientData['patient'] as PatientModel;
        final serviceName = patientData['serviceName'];

        return Card(
          elevation: 5,
          margin: const EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Use a Stack to build the gradient header and the white content container.
      body: Stack(
        children: [
          // Full-screen gradient background with header text.
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xff8968CD), Color(0xff663399)],
              ),
            ),
            child: const Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(top: 50),
                child: Text(
                  "Patient Records",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          // White container with rounded top corners for content.
          Positioned(
            top: 120,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : (patientsWithServices.isEmpty
                      ? const Center(child: Text("No records available."))
                      : _buildPatientsList()),
            ),
          ),
        ],
      ),
    );
  }
}
