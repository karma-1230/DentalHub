// // // ignore_for_file: use_build_context_synchronously

// // import 'package:flutter/material.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:url_launcher/url_launcher.dart';

// // class ManageAppointmentsScreen extends StatefulWidget {
// //   const ManageAppointmentsScreen({super.key});

// //   @override
// //   _ManageAppointmentsScreenState createState() =>
// //       _ManageAppointmentsScreenState();
// // }

// // class _ManageAppointmentsScreenState extends State<ManageAppointmentsScreen> {
// //   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
// //   String doctorName = "Loading...";
// //   String serviceName = "Loading...";

// //   Future<void> acceptAppointment(String appointmentId) async {
// //     DateTime? selectedDateTime = await showAcceptDialog();

// //     if (selectedDateTime == null) return;

// //     await _firestore.collection('appointments').doc(appointmentId).update({
// //       'status': 'Accepted',
// //       'appointmentTime': selectedDateTime,
// //     });

// //     Navigator.pop(context);

// //     ScaffoldMessenger.of(context).showSnackBar(
// //       const SnackBar(content: Text("Appointment accepted")),
// //     );
// //   }

// //   Future<void> declineAppointment(String appointmentId) async {
// //     // Update appointment status to Declined.
// //     await _firestore.collection('appointments').doc(appointmentId).delete();
// //     Navigator.pop(context);
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       const SnackBar(content: Text("Appointment declined")),
// //     );
// //   }

// //   Future<DateTime?> showAcceptDialog() async {
// //     DateTime? selectedDate;

// //     return await showDialog<DateTime>(
// //       context: context,
// //       builder: (context) {
// //         return Dialog(
// //           shape:
// //               RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
// //           child: StatefulBuilder(
// //             builder: (context, setState) {
// //               return Padding(
// //                 padding: const EdgeInsets.all(16),
// //                 child: Column(
// //                   mainAxisSize: MainAxisSize.min,
// //                   children: [
// //                     SizedBox(
// //                       height: 10,
// //                     ),
// //                     const Text(
// //                       "Select Appointment Time",
// //                       style:
// //                           TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //                     ),
// //                     const SizedBox(height: 40),
// //                     ElevatedButton(
// //                       style: ElevatedButton.styleFrom(
// //                           backgroundColor: Colors.deepPurpleAccent),
// //                       onPressed: () async {
// //                         DateTime? picked = await showDatePicker(
// //                           context: context,
// //                           initialDate: DateTime.now(),
// //                           firstDate: DateTime.now(),
// //                           lastDate: DateTime(2100),
// //                         );
// //                         TimeOfDay? time = await showTimePicker(
// //                           context: context,
// //                           initialTime: TimeOfDay.now(),
// //                         );
// //                         if (time != null) {
// //                           setState(() {
// //                             selectedDate = DateTime(
// //                               picked!.year,
// //                               picked.month,
// //                               picked.day,
// //                               time.hour,
// //                               time.minute,
// //                             );
// //                           });
// //                         }
// //                       },
// //                       child: Row(
// //                         mainAxisSize: MainAxisSize.min,
// //                         children: [
// //                           Icon(Icons.timer, color: Colors.white),
// //                           SizedBox(
// //                             width: 10,
// //                           ),
// //                           const Text(
// //                             "Select Date & Time",
// //                             style: TextStyle(color: Colors.white),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                     const SizedBox(height: 10),
// //                     ElevatedButton(
// //                       style: ElevatedButton.styleFrom(
// //                           backgroundColor: Colors.deepPurpleAccent),
// //                       onPressed: () {
// //                         if (selectedDate != null) {
// //                           Navigator.pop(context, selectedDate);
// //                         }
// //                       },
// //                       child: const Text(
// //                         "Confirm",
// //                         style: TextStyle(color: Colors.white),
// //                       ),
// //                     ),
// //                     SizedBox(
// //                       height: 10,
// //                     ),
// //                   ],
// //                 ),
// //               );
// //             },
// //           ),
// //         );
// //       },
// //     );
// //   }

// //   void contactPatient(String phoneNumber) async {
// //     final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
// //     if (await canLaunchUrl(phoneUri)) {
// //       await launchUrl(phoneUri);
// //     } else {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text("Could not launch dialer")),
// //       );
// //     }
// //   }

// //   void showAppointmentDetails(DocumentSnapshot appointment) {
// //     showModalBottomSheet(
// //       context: context,
// //       isScrollControlled: true,
// //       shape: const RoundedRectangleBorder(
// //         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
// //       ),
// //       builder: (context) {
// //         Map<String, dynamic> data = appointment.data() as Map<String, dynamic>;

// //         return FutureBuilder<List<String>>(
// //           future:
// //               _fetchDoctorAndServiceName(data['doctorId'], data['serviceId']),
// //           builder: (context, snapshot) {
// //             return Padding(
// //               padding: const EdgeInsets.all(16.0),
// //               child: Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   Center(
// //                     child: Container(
// //                       height: 5,
// //                       width: 50,
// //                       decoration: BoxDecoration(
// //                         color: Colors.grey[400],
// //                         borderRadius: BorderRadius.circular(10),
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   const Text(
// //                     "Appointment Details",
// //                     style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
// //                   ),
// //                   const Divider(),
// //                   Text("📅 Date: ${data['appointmentTime']}",
// //                       style: const TextStyle(fontSize: 16)),
// //                   SizedBox(
// //                     height: 05,
// //                   ),
// //                   Text("👨‍⚕️ Doctor: $doctorName",
// //                       style: const TextStyle(fontSize: 16)),
// //                   SizedBox(
// //                     height: 05,
// //                   ),
// //                   Text("💆 Service: $serviceName",
// //                       style: const TextStyle(fontSize: 16)),
// //                   SizedBox(
// //                     height: 05,
// //                   ),
// //                   Text("📞 Contact: ${data['contact']}",
// //                       style: const TextStyle(fontSize: 16)),
// //                   Divider(),
// //                   const SizedBox(height: 20),
// //                   Column(
// //                     children: [
// //                       Row(
// //                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
// //                         children: [
// //                           ElevatedButton.icon(
// //                             onPressed: () => acceptAppointment(appointment.id),
// //                             icon: const Icon(Icons.check, color: Colors.white),
// //                             label: const Text("Accept"),
// //                             style: ElevatedButton.styleFrom(
// //                               backgroundColor: Colors.green,
// //                               padding:
// //                                   const EdgeInsets.symmetric(horizontal: 20),
// //                             ),
// //                           ),
// //                           ElevatedButton.icon(
// //                             onPressed: () => declineAppointment(appointment.id),
// //                             icon: const Icon(Icons.close, color: Colors.white),
// //                             label: const Text("Decline"),
// //                             style: ElevatedButton.styleFrom(
// //                               backgroundColor: Colors.red,
// //                               padding:
// //                                   const EdgeInsets.symmetric(horizontal: 20),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                       ElevatedButton.icon(
// //                         onPressed: () => contactPatient(data['contact']),
// //                         icon: const Icon(Icons.phone, color: Colors.white),
// //                         label: const Text("Contact"),
// //                         style: ElevatedButton.styleFrom(
// //                           backgroundColor: Colors.blue,
// //                           padding: const EdgeInsets.symmetric(horizontal: 20),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                   const SizedBox(height: 10),
// //                 ],
// //               ),
// //             );
// //           },
// //         );
// //       },
// //     );
// //   }

// //   Future<List<String>> _fetchDoctorAndServiceName(
// //       String doctorId, String serviceId) async {
// //     try {
// //       DocumentSnapshot doctorSnapshot =
// //           await _firestore.collection('doctors').doc(doctorId).get();
// //       if (doctorSnapshot.exists) {
// //         Map<String, dynamic> doctorData =
// //             doctorSnapshot.data() as Map<String, dynamic>;
// //         doctorName = "${doctorData['fName']} ${doctorData['lName']}";
// //       }

// //       DocumentSnapshot serviceSnapshot =
// //           await _firestore.collection('services').doc(serviceId).get();
// //       if (serviceSnapshot.exists) {
// //         Map<String, dynamic> serviceData =
// //             serviceSnapshot.data() as Map<String, dynamic>;
// //         serviceName = serviceData['name'];
// //       }
// //     } catch (e) {
// //       debugPrint("Error fetching names: $e");
// //     }

// //     return [doctorName, serviceName];
// //   }

// //   Widget _buildAppointmentsList() {
// //     return StreamBuilder<QuerySnapshot>(
// //       stream: _firestore
// //           .collection('appointments')
// //           .where('status', isEqualTo: 'Pending')
// //           .snapshots(),
// //       builder: (context, snapshot) {
// //         if (snapshot.connectionState == ConnectionState.waiting) {
// //           return const Center(child: CircularProgressIndicator());
// //         }
// //         if (snapshot.hasError) {
// //           return Center(child: Text("Error: ${snapshot.error}"));
// //         }
// //         final appointments = snapshot.data?.docs ?? [];
// //         if (appointments.isEmpty) {
// //           return const Center(child: Text("No pending appointments"));
// //         }
// //         return ListView.builder(
// //           itemCount: appointments.length,
// //           itemBuilder: (context, index) {
// //             var data = appointments[index].data() as Map<String, dynamic>;
// //             return Padding(
// //               padding: const EdgeInsets.symmetric(vertical: 10.0),
// //               child: Container(
// //                 decoration: BoxDecoration(
// //                     border: Border.all(color: Colors.black),
// //                     borderRadius: BorderRadius.circular(14)),
// //                 child: ListTile(
// //                   title: Text("📅 ${data['appointmentTime']}"),
// //                   subtitle: Text("\n📞 Contact: ${data['contact']}"),
// //                   trailing: const Icon(Icons.arrow_forward_ios),
// //                   onTap: () => showAppointmentDetails(appointments[index]),
// //                 ),
// //               ),
// //             );
// //           },
// //         );
// //       },
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     // Using a Stack to build the gradient background with header text
// //     // and a white container for the appointment list.
// //     return Scaffold(
// //       body: Stack(
// //         children: [
// //           // Gradient background with header.
// //           Container(
// //             width: double.infinity,
// //             height: double.infinity,
// //             decoration: const BoxDecoration(
// //               gradient: LinearGradient(
// //                 begin: Alignment.topCenter,
// //                 end: Alignment.bottomCenter,
// //                 colors: [Color(0xff8968CD), Color(0xff663399)],
// //               ),
// //             ),
// //             child: const Align(
// //               alignment: Alignment.topCenter,
// //               child: Padding(
// //                 padding: EdgeInsets.only(top: 50),
// //                 child: Text(
// //                   "Manage Appointments",
// //                   style: TextStyle(
// //                       fontSize: 25,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.white),
// //                 ),
// //               ),
// //             ),
// //           ),
// //           // White container with rounded top corners for content.
// //           Positioned(
// //             top: 130,
// //             left: 0,
// //             right: 0,
// //             bottom: 0,
// //             child: Container(
// //               padding: const EdgeInsets.all(16.0),
// //               decoration: const BoxDecoration(
// //                 color: Colors.white,
// //                 borderRadius: BorderRadius.only(
// //                   topLeft: Radius.circular(30),
// //                   topRight: Radius.circular(30),
// //                 ),
// //               ),
// //               child: _buildAppointmentsList(),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// // ignore_for_file: use_build_context_synchronously

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';

// class ManageAppointmentsScreen extends StatefulWidget {
//   const ManageAppointmentsScreen({super.key});

//   @override
//   _ManageAppointmentsScreenState createState() =>
//       _ManageAppointmentsScreenState();
// }

// class _ManageAppointmentsScreenState extends State<ManageAppointmentsScreen> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // Accept appointment with selected date/time
//   Future<void> acceptAppointment(String appointmentId) async {
//     DateTime? selectedDateTime = await showAcceptDialog();
//     if (selectedDateTime == null) return;

//     await _firestore.collection('appointments').doc(appointmentId).update({
//       'status': 'Accepted',
//       'appointmentTime': selectedDateTime.toIso8601String(),
//     });

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Appointment accepted")),
//     );
//   }

//   // Decline appointment (delete)
//   Future<void> declineAppointment(String appointmentId) async {
//     await _firestore.collection('appointments').doc(appointmentId).delete();
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Appointment declined")),
//     );
//   }

//   // Show date/time picker for accepting appointment
//   Future<DateTime?> showAcceptDialog() async {
//     DateTime? selectedDate;

//     return await showDialog<DateTime>(
//       context: context,
//       builder: (context) {
//         return Dialog(
//           shape:
//               RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//           child: StatefulBuilder(
//             builder: (context, setState) {
//               return Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Text(
//                       "Select Appointment Time",
//                       style:
//                           TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                     ),
//                     const SizedBox(height: 20),
//                     ElevatedButton.icon(
//                       onPressed: () async {
//                         DateTime? picked = await showDatePicker(
//                           context: context,
//                           initialDate: DateTime.now(),
//                           firstDate: DateTime.now(),
//                           lastDate: DateTime(2100),
//                         );
//                         if (picked != null) {
//                           TimeOfDay? time = await showTimePicker(
//                             context: context,
//                             initialTime: TimeOfDay.now(),
//                           );
//                           if (time != null) {
//                             setState(() {
//                               selectedDate = DateTime(
//                                 picked.year,
//                                 picked.month,
//                                 picked.day,
//                                 time.hour,
//                                 time.minute,
//                               );
//                             });
//                           }
//                         }
//                       },
//                       icon: const Icon(Icons.timer, color: Colors.white),
//                       label: const Text("Select Date & Time"),
//                       style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.deepPurpleAccent),
//                     ),
//                     const SizedBox(height: 10),
//                     ElevatedButton(
//                       onPressed: () {
//                         if (selectedDate != null) {
//                           Navigator.pop(context, selectedDate);
//                         }
//                       },
//                       child: const Text("Confirm"),
//                       style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.deepPurpleAccent),
//                     ),
//                   ],
//                 ),
//               );
//             },
//           ),
//         );
//       },
//     );
//   }

//   // Launch phone dialer
//   void contactPatient(String phoneNumber) async {
//     final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
//     if (await canLaunchUrl(phoneUri)) {
//       await launchUrl(phoneUri);
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Could not launch dialer")),
//       );
//     }
//   }

//   // Fetch doctor and service names
//   Future<List<String>> _fetchDoctorAndServiceName(
//       String doctorId, String serviceId) async {
//     String doctorName = "Unknown Doctor";
//     String serviceName = "Unknown Service";

//     try {
//       final doctorSnapshot =
//           await _firestore.collection('doctors').doc(doctorId).get();
//       if (doctorSnapshot.exists) {
//         final doctorData = doctorSnapshot.data() as Map<String, dynamic>;
//         doctorName = "${doctorData['fName']} ${doctorData['lName']}";
//       }

//       final serviceSnapshot =
//           await _firestore.collection('services').doc(serviceId).get();
//       if (serviceSnapshot.exists) {
//         final serviceData = serviceSnapshot.data() as Map<String, dynamic>;
//         serviceName = serviceData['name'];
//       }
//     } catch (e) {
//       debugPrint("Error fetching names: $e");
//     }

//     return [doctorName, serviceName];
//   }

//   // Show appointment details modal
//   void showAppointmentDetails(DocumentSnapshot appointment) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) {
//         final data = appointment.data() as Map<String, dynamic>;

//         return FutureBuilder<List<String>>(
//           future:
//               _fetchDoctorAndServiceName(data['doctorId'], data['serviceId']),
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const SizedBox(
//                 height: 200,
//                 child: Center(child: CircularProgressIndicator()),
//               );
//             }
//             if (snapshot.hasError) {
//               return SizedBox(
//                 height: 200,
//                 child: Center(child: Text("Error: ${snapshot.error}")),
//               );
//             }

//             final doctorName = snapshot.data?[0] ?? "Unknown Doctor";
//             final serviceName = snapshot.data?[1] ?? "Unknown Service";

//             return Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Center(
//                     child: Container(
//                       height: 5,
//                       width: 50,
//                       decoration: BoxDecoration(
//                         color: Colors.grey[400],
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   const Text(
//                     "Appointment Details",
//                     style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                   ),
//                   const Divider(),
//                   Text("📅 Date: ${data['appointmentTime']}",
//                       style: const TextStyle(fontSize: 16)),
//                   const SizedBox(height: 5),
//                   Text("👨‍⚕️ Doctor: $doctorName",
//                       style: const TextStyle(fontSize: 16)),
//                   const SizedBox(height: 5),
//                   Text("💆 Service: $serviceName",
//                       style: const TextStyle(fontSize: 16)),
//                   const SizedBox(height: 5),
//                   Text("📞 Contact: ${data['contact']}",
//                       style: const TextStyle(fontSize: 16)),
//                   const Divider(),
//                   const SizedBox(height: 10),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: [
//                       ElevatedButton.icon(
//                         onPressed: () => acceptAppointment(appointment.id),
//                         icon: const Icon(Icons.check, color: Colors.white),
//                         label: const Text("Accept"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.green,
//                         ),
//                       ),
//                       ElevatedButton.icon(
//                         onPressed: () => declineAppointment(appointment.id),
//                         icon: const Icon(Icons.close, color: Colors.white),
//                         label: const Text("Decline"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.red,
//                         ),
//                       ),
//                       ElevatedButton.icon(
//                         onPressed: () => contactPatient(data['contact']),
//                         icon: const Icon(Icons.phone, color: Colors.white),
//                         label: const Text("Contact"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.blue,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   // Build appointment list
//   Widget _buildAppointmentsList() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: _firestore
//           .collection('appointments')
//           .where('status', isEqualTo: 'Pending')
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         if (snapshot.hasError) {
//           return Center(child: Text("Error: ${snapshot.error}"));
//         }

//         final appointments = snapshot.data?.docs ?? [];
//         if (appointments.isEmpty) {
//           return const Center(child: Text("No pending appointments"));
//         }

//         return ListView.builder(
//           itemCount: appointments.length,
//           itemBuilder: (context, index) {
//             final data = appointments[index].data() as Map<String, dynamic>;
//             return Padding(
//               padding: const EdgeInsets.symmetric(vertical: 10.0),
//               child: Container(
//                 decoration: BoxDecoration(
//                     border: Border.all(color: Colors.black),
//                     borderRadius: BorderRadius.circular(14)),
//                 child: ListTile(
//                   title: Text("📅 ${data['appointmentTime']}"),
//                   subtitle: Text("📞 Contact: ${data['contact']}"),
//                   trailing: const Icon(Icons.arrow_forward_ios),
//                   onTap: () => showAppointmentDetails(appointments[index]),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Gradient header
//           Container(
//             width: double.infinity,
//             height: double.infinity,
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//                 colors: [Color(0xff8968CD), Color(0xff663399)],
//               ),
//             ),
//             child: const Align(
//               alignment: Alignment.topCenter,
//               child: Padding(
//                 padding: EdgeInsets.only(top: 50),
//                 child: Text(
//                   "Manage Appointments",
//                   style: TextStyle(
//                       fontSize: 25,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white),
//                 ),
//               ),
//             ),
//           ),
//           // White container for list
//           Positioned(
//             top: 130,
//             left: 0,
//             right: 0,
//             bottom: 0,
//             child: Container(
//               padding: const EdgeInsets.all(16.0),
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.only(
//                   topLeft: Radius.circular(30),
//                   topRight: Radius.circular(30),
//                 ),
//               ),
//               child: _buildAppointmentsList(),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:clinic_app1/widgets/neo_components.dart';
import 'package:url_launcher/url_launcher.dart';

class ManageAppointmentsScreen extends StatefulWidget {
  const ManageAppointmentsScreen({super.key});

  @override
  _ManageAppointmentsScreenState createState() =>
      _ManageAppointmentsScreenState();
}

class _ManageAppointmentsScreenState extends State<ManageAppointmentsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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

  Future<void> acceptAppointment(String appointmentId) async {
    DateTime? selectedDateTime = await showAcceptDialog();

    if (selectedDateTime == null || !mounted) return;
    try {
      await _firestore.collection('appointments').doc(appointmentId).update({
        'status': 'Accepted',
        'appointmentTime': selectedDateTime,
      });
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Appointment accepted")),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not accept appointment: $error")),
      );
    }
  }

  Future<void> declineAppointment(String appointmentId) async {
    try {
      await _firestore
          .collection('appointments')
          .doc(appointmentId)
          .update({'status': 'Declined'});
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Appointment declined")),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not decline appointment: $error")),
      );
    }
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
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 10),
                    const Text(
                      "Select Appointment Time",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 40),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurpleAccent),
                      onPressed: () async {
                        DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );
                        if (picked == null) return;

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
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.timer, color: Colors.white),
                          SizedBox(width: 10),
                          Text(
                            "Select Date & Time",
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurpleAccent),
                      onPressed: () {
                        if (selectedDate != null) {
                          Navigator.pop(context, selectedDate);
                        }
                      },
                      child: const Text(
                        "Confirm",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 10),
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
    if (phoneNumber.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Patient phone number is unavailable.")),
      );
      return;
    }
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
        final data = appointment.data() as Map<String, dynamic>;

        return FutureBuilder<Map<String, String>>(
          future:
              _fetchDoctorAndServiceName(data['doctorId'], data['serviceId']),
          builder: (context, snapshot) {
            final doctorName = snapshot.data?['doctor'] ??
                (snapshot.hasError ? 'Unavailable' : 'Loading...');
            final serviceName = snapshot.data?['service'] ??
                (snapshot.hasError ? 'Unavailable' : 'Loading...');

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
                  if (snapshot.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Some details could not be loaded: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  const Divider(),
                  Text(
                      "📅 Date: ${_formatAppointmentTime(data['appointmentTime'])}",
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 5),
                  Text("👨‍⚕️ Doctor: $doctorName",
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 5),
                  Text("💆 Service: $serviceName",
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 5),
                  Text("📞 Contact: ${data['contact']}",
                      style: const TextStyle(fontSize: 16)),
                  const Divider(),
                  const SizedBox(height: 20),
                  Column(
                    children: [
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
                      ElevatedButton.icon(
                        onPressed: () => contactPatient(data['contact']),
                        icon: const Icon(Icons.phone, color: Colors.white),
                        label: const Text("Contact"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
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

  Future<Map<String, String>> _fetchDoctorAndServiceName(
      String doctorId, String serviceId) async {
    String doctorName = "Unknown";
    String serviceName = "Unknown";

    final doctorSnapshot =
        await _firestore.collection('doctors').doc(doctorId).get();
    if (doctorSnapshot.exists) {
      final doctorData = doctorSnapshot.data() as Map<String, dynamic>;
      doctorName =
          "${doctorData['fName'] ?? ''} ${doctorData['lName'] ?? ''}".trim();
    }

    final serviceSnapshot =
        await _firestore.collection('services').doc(serviceId).get();
    if (serviceSnapshot.exists) {
      final serviceData = serviceSnapshot.data() as Map<String, dynamic>;
      serviceName = serviceData['name'] as String? ?? 'Unknown';
    }

    return {'doctor': doctorName, 'service': serviceName};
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
          padding: const EdgeInsets.only(bottom: 12),
          itemCount: appointments.length,
          itemBuilder: (context, index) {
            final data = appointments[index].data() as Map<String, dynamic>;
            return Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_month_outlined),
                title: Text(
                  _formatAppointmentTime(data['appointmentTime']),
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                subtitle: Text(
                  'PATIENT PHONE  /  ${data['contact'] ?? 'Unavailable'}',
                ),
                trailing: const Icon(Icons.arrow_forward),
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
    return Scaffold(
      appBar: AppBar(title: const Text('MANAGE APPOINTMENTS')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const NeoPageHeader(
              eyebrow: 'Admin / scheduling',
              title: 'Requests to review.',
              subtitle: 'Accept and schedule visits, or record a decline.',
            ),
            const SizedBox(height: 18),
            Expanded(child: _buildAppointmentsList()),
          ],
        ),
      ),
    );
  }
}
