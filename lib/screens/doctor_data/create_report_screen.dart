// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  Future<void> _saveRecord() async {
    if (_titleController.text.isEmpty ||
        _remarksController.text.isEmpty ||
        _prescriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      FirebaseFirestore firestore = FirebaseFirestore.instance;

      // Save the patient record
      await firestore.collection('patient_records').add({
        'title': _titleController.text.trim(),
        'appointmentId': widget.appointmentId,
        'patientId': widget.patientId,
        'doctorId': widget.doctorId,
        'remarks': _remarksController.text.trim(),
        'prescription': _prescriptionController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Update the appointment status to "Completed"
      await firestore
          .collection('appointments')
          .doc(widget.appointmentId)
          .update({
        'status': 'Completed',
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Record saved and appointment marked as Completed!')),
      );

      Navigator.pop(context); // Close the screen after saving
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving record: $e')),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Patient Record'),
      ),
      body: Padding(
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
                      onPressed: _saveRecord,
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
    );
  }
}
