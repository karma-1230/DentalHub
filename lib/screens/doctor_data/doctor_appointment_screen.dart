import 'package:clinic_app1/screens/doctor_data/create_report_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DoctorAppointmentScreen extends StatefulWidget {
  const DoctorAppointmentScreen({super.key});

  @override
  State<DoctorAppointmentScreen> createState() =>
      _DoctorAppointmentScreenState();
}

class _DoctorAppointmentScreenState extends State<DoctorAppointmentScreen> {
  String? _doctorId;
  final Map<String, Future<String>> _patientNameFutures = {};

  @override
  void initState() {
    super.initState();
    _doctorId = FirebaseAuth.instance.currentUser?.uid;
  }

  DateTime? _dateFrom(dynamic value) {
    return switch (value) {
      Timestamp timestamp => timestamp.toDate(),
      DateTime dateTime => dateTime,
      String text => DateTime.tryParse(text),
      _ => null,
    };
  }

  String _formatAppointmentTime(dynamic value) {
    final dateTime = _dateFrom(value);
    return dateTime == null
        ? 'Time unavailable'
        : DateFormat('EEE, MMM d, yyyy • h:mm a').format(dateTime);
  }

  Future<String> _fetchPatientName(String patientId) async {
    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(patientId)
        .get();
    final userData = userDoc.data();
    if (userData == null) return 'Unknown patient';
    return '${userData['fName'] ?? ''} ${userData['lName'] ?? ''}'.trim();
  }

  Future<String> _patientName(String patientId) =>
      _patientNameFutures.putIfAbsent(
        patientId,
        () => _fetchPatientName(patientId),
      );

  Future<void> _markMissed(String appointmentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark visit missed?'),
        content: const Text(
          'This changes the patient appointment status to missed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('KEEP SCHEDULED'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('MARK MISSED'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final appointmentRef = FirebaseFirestore.instance
          .collection('appointments')
          .doc(appointmentId);
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final appointment = await transaction.get(appointmentRef);
        final data = appointment.data();
        if (data == null ||
            data['status'] != 'Accepted' ||
            data['doctorId'] != _doctorId) {
          throw StateError('This appointment is no longer available.');
        }
        final appointmentDate = _dateFrom(data['appointmentTime']);
        if (appointmentDate?.isAfter(DateTime.now()) == true) {
          throw StateError('A future appointment cannot be marked as missed.');
        }
        transaction.update(appointmentRef, {'status': 'Missed'});
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment marked as missed.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update appointment: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final doctorId = _doctorId;
    if (doctorId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('DOCTOR APPOINTMENTS')),
        body: const Center(child: Text('Sign in to view appointments.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('DOCTOR APPOINTMENTS')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('appointments')
            .where('doctorId', isEqualTo: doctorId)
            .where('status', isEqualTo: 'Accepted')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load appointments: ${snapshot.error}'),
              ),
            );
          }

          final appointments = snapshot.data?.docs ?? [];
          if (appointments.isEmpty) {
            return const Center(child: Text('No accepted appointments yet.'));
          }

          final today = DateTime.now();
          final todayAppointments =
              <QueryDocumentSnapshot<Map<String, dynamic>>>[];
          final upcomingAppointments =
              <QueryDocumentSnapshot<Map<String, dynamic>>>[];
          final pastAppointments =
              <QueryDocumentSnapshot<Map<String, dynamic>>>[];
          final unscheduledAppointments =
              <QueryDocumentSnapshot<Map<String, dynamic>>>[];

          for (final appointment in appointments) {
            final appointmentDate =
                _dateFrom(appointment.data()['appointmentTime']);
            if (appointmentDate == null) {
              unscheduledAppointments.add(appointment);
            } else if (DateUtils.isSameDay(appointmentDate, today)) {
              todayAppointments.add(appointment);
            } else if (appointmentDate.isAfter(today)) {
              upcomingAppointments.add(appointment);
            } else {
              pastAppointments.add(appointment);
            }
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (todayAppointments.isNotEmpty)
                _buildSection('TODAY', todayAppointments, doctorId),
              if (upcomingAppointments.isNotEmpty)
                _buildSection('UPCOMING', upcomingAppointments, doctorId),
              if (pastAppointments.isNotEmpty)
                _buildSection(
                    'PAST — UPDATE STATUS', pastAppointments, doctorId),
              if (unscheduledAppointments.isNotEmpty)
                _buildSection(
                    'TIME UNAVAILABLE', unscheduledAppointments, doctorId),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection(
    String title,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> appointments,
    String doctorId,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            title,
            style:
                const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
          ),
        ),
        for (final appointment in appointments)
          _buildAppointmentCard(appointment, doctorId),
      ],
    );
  }

  Widget _buildAppointmentCard(
    QueryDocumentSnapshot<Map<String, dynamic>> appointment,
    String doctorId,
  ) {
    final appointmentData = appointment.data();
    final patientId = appointmentData['userId'] as String?;
    final appointmentDate = _dateFrom(appointmentData['appointmentTime']);
    final canMarkMissed =
        appointmentDate == null || !appointmentDate.isAfter(DateTime.now());
    if (patientId == null || patientId.isEmpty) {
      return const Card(
        child: ListTile(title: Text('Appointment has no patient record.')),
      );
    }

    return FutureBuilder<String>(
      future: _patientName(patientId),
      builder: (context, snapshot) {
        return Card(
          child: ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(
              snapshot.hasError
                  ? 'Patient details unavailable'
                  : snapshot.data ?? 'Loading patient…',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            subtitle: Text(
              _formatAppointmentTime(appointmentData['appointmentTime']),
            ),
            trailing: canMarkMissed
                ? PopupMenuButton<String>(
                    tooltip: 'Appointment actions',
                    onSelected: (action) {
                      if (action == 'missed') _markMissed(appointment.id);
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'missed',
                        child: Text('Mark missed'),
                      ),
                    ],
                  )
                : const Icon(Icons.arrow_forward),
            onTap: () {
              if (appointmentDate?.isAfter(DateTime.now()) == true) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('A report can be created after the visit.'),
                  ),
                );
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CreatePatientRecordScreen(
                    appointmentId: appointment.id,
                    patientId: patientId,
                    doctorId: doctorId,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
