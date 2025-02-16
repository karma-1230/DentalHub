// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:clinic_app1/models/service.dart';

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
        backgroundColor: Color(0xff8968CD),
        toolbarHeight: 32,
      ),
      body: Stack(
        children: [
          // Full-screen gradient background with header text.
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff8968CD), Color(0xff663399)],
                begin: Alignment.topCenter,
                end: Alignment.center,
              ),
            ),
            child: const Align(
              alignment: Alignment.topCenter,
              child: Text(
                "Create Appointment",
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          // White container with rounded top corners for the form.
          Positioned(
            top: 80,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 10,),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(widget.service.name,
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(widget.service.description,style: TextStyle(fontWeight: FontWeight.w700,fontSize: 17),)
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Fetch and display available doctors.
                    FutureBuilder<List<QueryDocumentSnapshot>>(
                      future: _fetchDoctors(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError ||
                            !snapshot.hasData ||
                            snapshot.data!.isEmpty) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                  'No doctors available for this service.',style: TextStyle(fontWeight: FontWeight.w600),),
                            ],
                          );
                        }
                        final doctors = snapshot.data!;
                        return DropdownButtonFormField<String>(
                          value: selectedDoctorId,
                          decoration: const InputDecoration(
                            labelText: 'Select Doctor',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(Radius.circular(14)),
                            ),
                          ),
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
                    // Appointment Date Picker.
                    TextField(
                      controller: _appointmentTimeController,
                      decoration: const InputDecoration(
                        labelText: 'Appointment Date',
                        suffixIcon: Icon(Icons.calendar_today),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(14)),
                        ),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('PKR ${widget.service.price}',style: TextStyle(fontWeight: FontWeight.w600,fontSize: 17,color: Colors.green[700]),),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (selectedDoctorId == null ||
                              _appointmentTimeController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      "Please select a doctor and date.")),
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
                                content:
                                    Text("Appointment created successfully!")),
                          );
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          fixedSize: const Size(200, 50),
                        ),
                        child: const Text(
                          'Book Appointment',
                          style:
                              TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
