// ignore_for_file: unrelated_type_equality_checks, library_private_types_in_public_api
import 'dart:developer';
import 'package:clinic_app1/models/patient.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:clinic_app1/models/appointment.dart';
import 'package:clinic_app1/screens/doctor_data/edit_patient_record_screen.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  _RecordsScreenState createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  PatientModel? patientData;

  @override
  void initState() {
    super.initState();
    _getPatientData();
  }

  Future<void> _getPatientData() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      log('Current user: ${currentUser.uid}');
      try {
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
        if (userDoc.exists) {
          log('User document exists');
          setState(() {
            patientData = PatientModel.fromJson(userDoc.data()!);
          });
        } else {
          log('User document does not exist');
        }
      } catch (e) {
        log('Error fetching user data: $e');
      }
    } else {
      log('No current user logged in');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Patient Records"),
        centerTitle: true,
      ),
      body: patientData == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPatientInfoCard(),
                  const SizedBox(height: 20),
                  _buildAppointmentsList(),
                ],
              ),
            ),
    );
  }

  Widget _buildPatientInfoCard() {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: ${patientData?.fullName ?? 'Loading...'}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('Email: ${patientData?.email ?? 'Loading...'}'),
            const SizedBox(height: 10),
            Text('Role: ${patientData?.isDoctor == true ? 'Doctor' : 'Patient'}'),
            const SizedBox(height: 10),
            Text('Contact: ${patientData?.phoneNumber ?? 'Not available'}'),
            const SizedBox(height: 10),
            Text('Address: ${patientData?.address ?? 'Not available'}'),
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => EditPatientRecordScreen(patientData: patientData!)));
                },
                child: const Text('Edit Profile')),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentsList() {
    return FutureBuilder<QuerySnapshot>(
      future: FirebaseFirestore.instance
          .collection('appointments')
          .where('patientId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
          .orderBy('appointmentDate', descending: true)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No appointments found.'));
        }

        final appointments = snapshot.data!.docs.map((doc) {
          return Appointment.fromJson(doc.data() as Map<String, dynamic>);
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Appointments:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: appointments.length,
              itemBuilder: (context, index) {
                final appointment = appointments[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  child: ListTile(
                    title: Text('Appointment on: ${appointment.appointmentDate.toLocal()}'),
                    subtitle: Text('Status: ${appointment.status}'),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}