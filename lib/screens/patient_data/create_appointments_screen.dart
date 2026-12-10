import 'package:clinic_app1/models/service.dart';
import 'package:clinic_app1/widgets/neo_components.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CreateAppointmentScreen extends StatefulWidget {
  const CreateAppointmentScreen({super.key, required this.service});

  final ServiceModel service;

  @override
  State<CreateAppointmentScreen> createState() =>
      _CreateAppointmentScreenState();
}

class _CreateAppointmentScreenState extends State<CreateAppointmentScreen> {
  final _appointmentDateController = TextEditingController();
  late final Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
      _doctorsFuture;
  String? _selectedDoctorId;
  DateTime? _selectedDate;
  bool _isBooking = false;

  @override
  void initState() {
    super.initState();
    _doctorsFuture = FirebaseFirestore.instance
        .collection('doctors')
        .where('services', arrayContains: widget.service.id)
        .get()
        .then((snapshot) => snapshot.docs);
  }

  @override
  void dispose() {
    _appointmentDateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (pickedDate == null || !mounted) return;
    _selectedDate = pickedDate;
    _appointmentDateController.text = DateFormat.yMMMd().format(pickedDate);
  }

  Future<void> _bookAppointment() async {
    final selectedDate = _selectedDate;
    final selectedDoctorId = _selectedDoctorId;
    if (selectedDoctorId == null || selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a doctor and preferred date.')),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in before booking an appointment.')),
      );
      return;
    }

    setState(() => _isBooking = true);
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final contact = userDoc.data()?['phoneNumber'] as String? ?? '';
      await FirebaseFirestore.instance.collection('appointments').add({
        'userId': user.uid,
        'doctorId': selectedDoctorId,
        'serviceId': widget.service.id,
        'appointmentTime': selectedDate.toIso8601String(),
        'status': 'Pending',
        'contact': contact,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Request sent. The clinic will confirm your time.'),
        ),
      );
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not book appointment: $error')),
      );
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('REQUEST AN APPOINTMENT')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          NeoPageHeader(
            eyebrow: 'Selected service',
            title: widget.service.name,
            subtitle: widget.service.description,
          ),
          const SizedBox(height: 22),
          Text(
            'PRICE  /  PKR ${widget.service.price.toStringAsFixed(0)}',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          const SizedBox(height: 22),
          FutureBuilder<List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
            future: _doctorsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Text('Could not load doctors: ${snapshot.error}');
              }
              final doctors = snapshot.data ?? [];
              if (doctors.isEmpty) {
                return const Text('No doctors offer this service right now.');
              }

              return DropdownButtonFormField<String>(
                initialValue: _selectedDoctorId,
                decoration: const InputDecoration(labelText: 'Select doctor'),
                items: doctors.map((doc) {
                  final doctor = doc.data();
                  final name =
                      '${doctor['fName'] ?? ''} ${doctor['lName'] ?? ''}'.trim();
                  return DropdownMenuItem(
                    value: doc.id,
                    child: Text(name.isEmpty ? 'Doctor' : name),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedDoctorId = value),
              );
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _appointmentDateController,
            readOnly: true,
            onTap: _selectDate,
            decoration: const InputDecoration(
              labelText: 'Preferred appointment date',
              suffixIcon: Icon(Icons.calendar_month_outlined),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'The clinic will contact you to confirm the appointment time.',
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _isBooking ? null : _bookAppointment,
            icon: _isBooking
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send_outlined),
            label: Text(_isBooking ? 'SENDING REQUEST' : 'REQUEST VISIT'),
          ),
        ],
      ),
    );
  }
}
