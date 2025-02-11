import 'package:flutter/material.dart';
import 'package:clinic_app1/models/service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreateAppointmentScreen extends StatefulWidget {
  final ServiceModel service;

  const CreateAppointmentScreen({super.key, required this.service});

  @override
  _CreateAppointmentScreenState createState() =>
      _CreateAppointmentScreenState();
}

class _CreateAppointmentScreenState extends State<CreateAppointmentScreen> {
  final _appointmentTimeController = TextEditingController();
  String? selectedDoctorId;

  Future<List<QueryDocumentSnapshot>> _fetchDoctors() async {
    QuerySnapshot doctorsSnapshot = await FirebaseFirestore.instance
        .collection('doctors')
        .where('services', arrayContains: widget.service.id)
        .get();
    return doctorsSnapshot.docs;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Appointment'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Service: ${widget.service.name}',
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text('Description: ${widget.service.description}'),
              const SizedBox(height: 10),
              Text('Price: \$${widget.service.price}'),
              const SizedBox(height: 20),
              FutureBuilder<List<QueryDocumentSnapshot>>(
                future: _fetchDoctors(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError ||
                      !snapshot.hasData ||
                      snapshot.data!.isEmpty) {
                    return const Text('No doctors available for this service.');
                  }

                  final doctors = snapshot.data!;

                  return DropdownButtonFormField<String>(
                    value: selectedDoctorId,
                    decoration:
                        const InputDecoration(labelText: 'Select Doctor'),
                    items: doctors.map((doc) {
                      final doctor = doc.data() as Map<String, dynamic>;
                      final doctorName =
                          "${doctor['fName']} ${doctor['lName']}";
                      return DropdownMenuItem(
                        value: doc.id,
                        child: Text(doctorName),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedDoctorId = value;
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _appointmentTimeController,
                decoration: const InputDecoration(
                  labelText: 'Appointment Date',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );

                  if (pickedDate != null) {
                    setState(() {
                      _appointmentTimeController.text =
                          "${pickedDate.toLocal()}".split(' ')[0];
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (selectedDoctorId == null ||
                      _appointmentTimeController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Please select a doctor and date.")),
                    );
                    return;
                  }

                  final user = FirebaseAuth.instance.currentUser;
                  if (user == null) return;

                  await FirebaseFirestore.instance
                      .collection('appointments')
                      .add({
                    'userId': user.uid,
                    'doctorId': selectedDoctorId,
                    'serviceId': widget.service.id,
                    'appointmentTime': _appointmentTimeController.text,
                    'status': 'Pending',
                    'contact': user.phoneNumber,
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text("Appointment created successfully!")),
                  );
                  Navigator.pop(context);
                },
                child: const Text('Book Appointment'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
