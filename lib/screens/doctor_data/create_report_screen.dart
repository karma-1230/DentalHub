// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreatePatientRecordScreen extends StatefulWidget {
  final String appointmentId;
  final String patientId;
  final String doctorId;

  const CreatePatientRecordScreen({
    super.key,
    required this.appointmentId,
    required this.patientId,
    required this.doctorId,
  });

  @override
  _CreatePatientRecordScreenState createState() =>
      _CreatePatientRecordScreenState();
}

class _CreatePatientRecordScreenState extends State<CreatePatientRecordScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  final TextEditingController _prescriptionController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _remarksController.dispose();
    _prescriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveRecord() async {
    if (_isSaving) return;
    if (_titleController.text.trim().isEmpty ||
        _remarksController.text.trim().isEmpty ||
        _prescriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      if (FirebaseAuth.instance.currentUser?.uid != widget.doctorId) {
        throw StateError('Sign in as the assigned doctor to save this record.');
      }
      final firestore = FirebaseFirestore.instance;
      final appointmentRef =
          firestore.collection('appointments').doc(widget.appointmentId);
      final recordRef = firestore.collection('patient_records').doc();
      await firestore.runTransaction((transaction) async {
        final appointment = await transaction.get(appointmentRef);
        final appointmentData = appointment.data();
        if (appointmentData == null ||
            appointmentData['status'] != 'Accepted' ||
            appointmentData['doctorId'] != widget.doctorId ||
            appointmentData['userId'] != widget.patientId) {
          throw StateError(
            'This appointment is no longer available for this patient record.',
          );
        }

        transaction.set(recordRef, {
          'title': _titleController.text.trim(),
          'appointmentId': widget.appointmentId,
          'patientId': widget.patientId,
          'doctorId': widget.doctorId,
          'remarks': _remarksController.text.trim(),
          'prescription': _prescriptionController.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        transaction.update(appointmentRef, {
          'status': 'Completed',
        });
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Record saved and appointment marked as Completed!')),
      );

      Navigator.pop(context); // Close the screen after saving
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving record: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Patient Record'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _remarksController,
                decoration: const InputDecoration(
                  labelText: 'Remarks',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _prescriptionController,
                decoration: const InputDecoration(
                  labelText: 'Prescription',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              _isSaving
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveRecord,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Save Record & Complete Appointment',
                            style: TextStyle(fontSize: 16)),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
