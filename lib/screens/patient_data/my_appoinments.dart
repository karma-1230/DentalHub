import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PatientAppointmentsScreen extends StatefulWidget {
  const PatientAppointmentsScreen({super.key});

  @override
  State<PatientAppointmentsScreen> createState() =>
      _PatientAppointmentsScreenState();
}

class _PatientAppointmentsScreenState extends State<PatientAppointmentsScreen> {
  String _selectedStatus = 'Pending';
  final List<String> _statuses = [
    'Pending',
    'Accepted',
    'Declined',
    'Cancelled',
    'Missed',
    'Completed',
  ];

  String _formatAppointmentTime(dynamic appointmentTime) {
    final DateTime? dateTime = switch (appointmentTime) {
      Timestamp timestamp => timestamp.toDate(),
      DateTime date => date,
      String value => DateTime.tryParse(value),
      _ => null,
    };
    return dateTime == null
        ? 'Time unavailable'
        : DateFormat('EEE, MMM d, yyyy • h:mm a').format(dateTime);
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange.shade900;
      case 'Accepted':
        return Colors.green.shade900;
      case 'Declined':
      case 'Cancelled':
      case 'Missed':
        return Colors.red.shade900;
      case 'Completed':
        return Colors.blue.shade900;
      default:
        return Colors.black;
    }
  }

  Future<void> _cancelAppointment(String appointmentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this request?'),
        content: const Text(
          'The clinic will see this appointment as cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('KEEP IT'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('CANCEL APPOINTMENT'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(appointmentId)
          .update({'status': 'Cancelled'});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment cancelled.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not cancel appointment: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('MY APPOINTMENTS')),
        body: const Center(child: Text('Sign in to view your appointments.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('MY APPOINTMENTS')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: _statuses.map((status) {
                final selected = _selectedStatus == status;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(status.toUpperCase()),
                    selected: selected,
                    onSelected: (value) {
                      if (value) setState(() => _selectedStatus = status);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('appointments')
                  .where('userId', isEqualTo: userId)
                  .where('status', isEqualTo: _selectedStatus)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Could not load appointments: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final appointments = snapshot.data?.docs ?? [];
                if (appointments.isEmpty) {
                  return Center(
                    child: Text('No ${_selectedStatus.toLowerCase()} appointments.'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: appointments.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final appointment = appointments[index].data();
                    final status = appointment['status'] as String? ?? 'Unknown';
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.calendar_month_outlined),
                        title: Text(
                          _formatAppointmentTime(
                            appointment['appointmentTime'],
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          status.toUpperCase(),
                          style: TextStyle(
                            color: _getStatusColor(status),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        trailing: status == 'Pending' || status == 'Accepted'
                            ? IconButton(
                                tooltip: 'Cancel appointment',
                                icon: const Icon(Icons.close),
                                onPressed: () =>
                                    _cancelAppointment(appointments[index].id),
                              )
                            : null,
                      ),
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
