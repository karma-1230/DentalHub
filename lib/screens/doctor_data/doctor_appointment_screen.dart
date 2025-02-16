import 'package:clinic_app1/screens/doctor_data/create_report_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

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

  String formatAppointmentTime(dynamic appointmentTime) {
    if (appointmentTime is Timestamp) {
      DateTime dateTime = appointmentTime.toDate();
      return DateFormat('EEE, MMM d, yyyy • h:mm a').format(dateTime);
    } else if (appointmentTime is String) {
      return appointmentTime;
    } else {
      return 'Unknown time';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Using a Stack to build a gradient header and a white container for content.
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
                  "Doctor Appointments",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          // White container with rounded top corners for the appointment list.
          Positioned(
            top: 130,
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
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('appointments')
                    .where('doctorId', isEqualTo: _doctorId)
                    .where('status', isEqualTo: 'Accepted')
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
                    return const Center(child: Text('No upcoming appointments.'));
                  }
                  return ListView.builder(
                    itemCount: appointments.length,
                    itemBuilder: (context, index) {
                      final appointmentData = appointments[index].data() as Map<String, dynamic>;
                      final appointmentId = appointments[index].id;
                      final patientId = appointmentData['userId'];
                      final appointmentTime = formatAppointmentTime(appointmentData['appointmentTime']);
                      const status = "Scheduled";

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                        child: ListTile(
                          title: Text(
                            '🕒 Time: $appointmentTime',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('📅 Status: $status'),
                          leading: const Icon(Icons.calendar_today),
                          trailing: const Icon(Icons.edit, color: Colors.blue),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CreatePatientRecordScreen(
                                  appointmentId: appointmentId,
                                  patientId: patientId,
                                  doctorId: _doctorId,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
