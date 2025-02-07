import 'package:flutter/material.dart';

class AcceptAppointmentsScreen extends StatelessWidget {
  final String doctorId;

  const AcceptAppointmentsScreen({super.key, required this.doctorId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Accept Appointments'),
        centerTitle: true,
      ),
      body: Center(
        child: Text('Doctor ID: $doctorId'),
      ),
    );
  }
}
