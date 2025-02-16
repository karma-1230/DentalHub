// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class ManageAppointmentsScreen extends StatefulWidget {
  const ManageAppointmentsScreen({super.key});

  @override
  _ManageAppointmentsScreenState createState() =>
      _ManageAppointmentsScreenState();
}

class _ManageAppointmentsScreenState extends State<ManageAppointmentsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> acceptAppointment(String appointmentId) async {
    DateTime? selectedDateTime = await showAcceptDialog();

    if (selectedDateTime == null) return;

    await _firestore.collection('appointments').doc(appointmentId).update({
      'status': 'Accepted',
      'appointmentTime': selectedDateTime,
    });

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Appointment accepted")),
    );
  }

  Future<void> declineAppointment(String appointmentId) async {
    // Update appointment status to Declined.
    await _firestore.collection('appointments').doc(appointmentId).update({
      'status': 'Declined',
    });
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Appointment declined")),
    );
  }

  Future<DateTime?> showAcceptDialog() async {
    DateTime? selectedDate;

    return await showDialog<DateTime>(
      context: context,
      builder: (context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context, null),
                      ),
                    ),
                    const Text(
                      "Select New Appointment Time",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () async {
                        DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          TimeOfDay? time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (time != null) {
                            setState(() {
                              selectedDate = DateTime(
                                picked.year,
                                picked.month,
                                picked.day,
                                time.hour,
                                time.minute,
                              );
                            });
                          }
                        }
                      },
                      child: const Text("Pick Date & Time"),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        if (selectedDate != null) {
                          Navigator.pop(context, selectedDate);
                        }
                      },
                      child: const Text("Confirm"),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void contactPatient(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not launch dialer")),
      );
    }
  }

  void showAppointmentDetails(DocumentSnapshot appointment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        Map<String, dynamic> data =
            appointment.data() as Map<String, dynamic>;

        return FutureBuilder<List<String>>(
          future:
              _fetchDoctorAndServiceName(data['doctorId'], data['serviceId']),
          builder: (context, snapshot) {
            String doctorName = "Loading...";
            String serviceName = "Loading...";
            if (snapshot.connectionState == ConnectionState.done &&
                snapshot.hasData) {
              doctorName = snapshot.data![0];
              serviceName = snapshot.data![1];
            }

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      height: 5,
                      width: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Appointment Details",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Divider(),
                  Text("📅 Date: ${data['appointmentTime']}",
                      style: const TextStyle(fontSize: 16)),
                  SizedBox(height: 05,),
                  Text("👨‍⚕️ Doctor: $doctorName",
                      style: const TextStyle(fontSize: 16)),
                  SizedBox(height: 05,),
                  Text("💆 Service: $serviceName",
                      style: const TextStyle(fontSize: 16)),
                  SizedBox(height: 05,),    
                  Text("📞 Contact: ${data['contact']}",
                      style: const TextStyle(fontSize: 16)),
                  Divider(),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => acceptAppointment(appointment.id),
                        icon: const Icon(Icons.check, color: Colors.white),
                        label: const Text("Accept"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding:
                              const EdgeInsets.symmetric(horizontal: 20),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => contactPatient(data['contact']),
                        icon: const Icon(Icons.phone, color: Colors.white),
                        label: const Text("Contact"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          padding:
                              const EdgeInsets.symmetric(horizontal: 20),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => declineAppointment(appointment.id),
                        icon: const Icon(Icons.close, color: Colors.white),
                        label: const Text("Decline"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding:
                              const EdgeInsets.symmetric(horizontal: 20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<List<String>> _fetchDoctorAndServiceName(
      String doctorId, String serviceId) async {
    String doctorName = "Unknown Doctor";
    String serviceName = "Unknown Service";

    try {
      DocumentSnapshot doctorSnapshot =
          await _firestore.collection('doctors').doc(doctorId).get();
      if (doctorSnapshot.exists) {
        Map<String, dynamic> doctorData =
            doctorSnapshot.data() as Map<String, dynamic>;
        doctorName = "${doctorData['fName']} ${doctorData['lName']}";
      }

      DocumentSnapshot serviceSnapshot =
          await _firestore.collection('services').doc(serviceId).get();
      if (serviceSnapshot.exists) {
        Map<String, dynamic> serviceData =
            serviceSnapshot.data() as Map<String, dynamic>;
        serviceName = serviceData['name'];
      }
    } catch (e) {
      debugPrint("Error fetching names: $e");
    }

    return [doctorName, serviceName];
  }

  Widget _buildAppointmentsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('appointments')
          .where('status', isEqualTo: 'Pending')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }
        final appointments = snapshot.data?.docs ?? [];
        if (appointments.isEmpty) {
          return const Center(child: Text("No pending appointments"));
        }
        return ListView.builder(
          itemCount: appointments.length,
          itemBuilder: (context, index) {
            var data = appointments[index].data() as Map<String, dynamic>;
            return Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black),
                borderRadius: BorderRadius.circular(14)
              ),
              child: ListTile(
                title: Text("📅 ${data['appointmentTime']}"),
                subtitle: Text("\n📞 Contact: ${data['contact']}"),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () => showAppointmentDetails(appointments[index]),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Using a Stack to build the gradient background with header text
    // and a white container for the appointment list.
    return Scaffold(
      body: Stack(
        children: [
          // Gradient background with header.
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
                  "Manage Appointments",
                  style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            ),
          ),
          // White container with rounded top corners for content.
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
              child: _buildAppointmentsList(),
            ),
          ),
        ],
      ),
    );
  }
}
