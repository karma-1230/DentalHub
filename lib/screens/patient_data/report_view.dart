import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class ReportViewScreen extends StatefulWidget {
  final Map<String, dynamic> report;

  const ReportViewScreen({super.key, required this.report});

  @override
  _ReportViewScreenState createState() => _ReportViewScreenState();
}

class _ReportViewScreenState extends State<ReportViewScreen> {
  String doctorName = "Loading...";
  String patientName = "Loading...";
  String serviceName = "Loading...";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    try {
      FirebaseFirestore firestore = FirebaseFirestore.instance;

      // Fetch doctor name
      if (widget.report['doctorId'] != null) {
        final doctorDoc = await firestore
            .collection('doctors')
            .doc(widget.report['doctorId'])
            .get();
        if (doctorDoc.exists) {
          final data = doctorDoc.data();
          doctorName = "${data?['fName']} ${data?['lName']}";
        }
      }

      // Fetch patient name
      if (widget.report['patientId'] != null) {
        final patientDoc = await firestore
            .collection('users')
            .doc(widget.report['patientId'])
            .get();
        if (patientDoc.exists) {
          final data = patientDoc.data();
          patientName = "${data?['fName']} ${data?['lName']}";
        }
      }

      // Fetch serviceId from appointment
      if (widget.report['appointmentId'] != null) {
        final appointmentDoc = await firestore
            .collection('appointments')
            .doc(widget.report['appointmentId'])
            .get();

        if (appointmentDoc.exists) {
          final appointmentData = appointmentDoc.data();
          String serviceId = appointmentData?['serviceId'];

          // Fetch service name using serviceId
          final serviceDoc =
              await firestore.collection('services').doc(serviceId).get();
          if (serviceDoc.exists) {
            final serviceData = serviceDoc.data();
            serviceName = serviceData?['name'] ?? "Unknown Service";
          }
                }
      }
    } catch (e) {
      log("Error fetching details: $e");
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> _savePdf(BuildContext context) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(
              child: pw.Text("Bukhari's Dentesthetica",
                  style: pw.TextStyle(
                      fontSize: 24, fontWeight: pw.FontWeight.bold)),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
                "   Date: ${widget.report['createdAt'].toDate().toString().split(' ')[0]}",
                style: pw.TextStyle(fontSize: 14)),
            pw.Text("   Doctor: $doctorName",
                style: pw.TextStyle(fontSize: 14)),
            pw.Text("   Patient: $patientName",
                style: pw.TextStyle(fontSize: 14)),
            pw.Text("  Service: $serviceName",
                style: pw.TextStyle(fontSize: 14)),
            pw.Divider(),
            pw.Text(" Remarks:",
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text(widget.report['remarks'] ?? "No remarks provided."),
            pw.SizedBox(height: 10),
            pw.Text(" Prescription & Treatment Plan:",
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text(
                widget.report['prescription'] ?? "No prescription provided."),
          ],
        ),
      ),
    );

    final Directory directory = await getApplicationDocumentsDirectory();
    final String filePath =
        '${directory.path}/Report_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final File file = File(filePath);
    await file.writeAsBytes(await pdf.save());

    OpenFile.open(filePath);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('PDF saved successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Report Details")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Clinic Name
                  const Center(
                    child: Text(
                      "Bukhari’s Dentesthetica",
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Date
                  Text(
                    "📅 Date: ${widget.report['createdAt'].toDate().toString().split(' ')[0]}",
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  // Doctor Details
                  _buildInfoCard(Icons.person, "Doctor", doctorName),

                  // Patient Details
                  _buildInfoCard(Icons.account_circle, "Patient", patientName),

                  // Service Details
                  _buildInfoCard(
                      Icons.medical_services, "Service", serviceName),

                  // Remarks
                  _buildInfoCard(Icons.note, "Remarks",
                      widget.report['remarks'] ?? "No remarks provided."),

                  // Prescription
                  _buildInfoCard(
                      Icons.local_pharmacy,
                      "Prescription & Treatment Plan",
                      widget.report['prescription'] ??
                          "No prescription provided."),

                  const SizedBox(height: 20),

                  // Save PDF Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _savePdf(context),
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text("Save as PDF"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        textStyle: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // Helper Widget for Information Sections
  Widget _buildInfoCard(IconData icon, String title, String value) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, size: 28, color: Colors.blue),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue)),
                  const SizedBox(height: 5),
                  Text(value, style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
