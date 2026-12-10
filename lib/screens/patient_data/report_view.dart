// ignore_for_file: use_build_context_synchronously
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:clinic_app1/widgets/neo_components.dart';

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
  bool _isExporting = false;
  String? detailsError;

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

      // Fetch serviceId from appointment and then service name
      if (widget.report['appointmentId'] != null) {
        final appointmentDoc = await firestore
            .collection('appointments')
            .doc(widget.report['appointmentId'])
            .get();
        if (appointmentDoc.exists) {
          final appointmentData = appointmentDoc.data();
          final serviceId = appointmentData?['serviceId'];
          if (serviceId is String && serviceId.isNotEmpty) {
            final serviceDoc =
                await firestore.collection('services').doc(serviceId).get();
            if (serviceDoc.exists) {
              final serviceData = serviceDoc.data();
              serviceName = serviceData?['name'] ?? "Unknown Service";
            }
          }
        }
      }
    } catch (e) {
      log("Error fetching details: $e");
      detailsError = 'Some report details could not be loaded.';
      doctorName = 'Unavailable';
      patientName = 'Unavailable';
      serviceName = 'Unavailable';
    }

    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _savePdf(BuildContext context) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      final pdf = pw.Document();
      final logoData = await rootBundle.load('assets/images/logo.png');
      final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());

      pdf.addPage(
        pw.Page(
          margin: pw.EdgeInsets.zero,
          build: (pw.Context context) {
            return pw.Container(
            // Border around the entire page.
            decoration: pw.BoxDecoration(
              border: pw.Border.all(width: 2),
            ),
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                // Header: Logo + Clinic Name.
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Image(logoImage, width: 60, height: 60),
                    pw.SizedBox(width: 10),
                    pw.Text(
                      "Dental Hub",
                      style: pw.TextStyle(
                        fontSize: 26,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.Divider(
                  thickness: 2,
                ),
                pw.SizedBox(height: 20),
                // Metadata Section with bold labels.
                pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(width: 1),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "Date: ${_formatDate(widget.report['createdAt'])}",
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text(
                        "Doctor: $doctorName",
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text(
                        "Patient: $patientName",
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text(
                        "Service: $serviceName",
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Divider(
                  thickness: 1,
                ),
                pw.SizedBox(height: 10),
                // Remarks Section
                pw.Text(
                  "Remarks:",
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  widget.report['remarks'] ?? "No remarks provided.",
                  style: pw.TextStyle(fontSize: 14),
                ),
                pw.SizedBox(height: 20),
                // Prescription Section
                pw.Text(
                  "Prescription & Treatment Plan:",
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  widget.report['prescription'] ?? "No prescription provided.",
                  style: pw.TextStyle(fontSize: 14),
                ),
              ],
            ),
            );
          },
        ),
      );

      final fileName =
          'DentalHub_Report_${DateTime.now().millisecondsSinceEpoch}.pdf';
      await Printing.sharePdf(bytes: await pdf.save(), filename: fileName);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF is ready to save or share.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not export PDF: $error')),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  String _formatDate(dynamic value) {
    final DateTime? date = switch (value) {
      Timestamp timestamp => timestamp.toDate(),
      DateTime dateTime => dateTime,
      String text => DateTime.tryParse(text),
      _ => null,
    };
    return date == null ? 'Date unavailable' : DateFormat.yMMMd().format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TREATMENT REPORT')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const NeoPageHeader(
                  eyebrow: 'Dental Hub / treatment record',
                  title: 'Your report.',
                  subtitle: 'A record of your completed clinic visit.',
                ),
                if (detailsError != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    detailsError!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
                const SizedBox(height: 18),
                NeoInfoRow(
                  icon: Icons.calendar_month_outlined,
                  label: 'Date',
                  value: _formatDate(widget.report['createdAt']),
                ),
                NeoInfoRow(
                  icon: Icons.person_outline,
                  label: 'Doctor',
                  value: doctorName,
                ),
                NeoInfoRow(
                  icon: Icons.account_circle_outlined,
                  label: 'Patient',
                  value: patientName,
                ),
                NeoInfoRow(
                  icon: Icons.medical_services_outlined,
                  label: 'Service',
                  value: serviceName,
                ),
                NeoInfoRow(
                  icon: Icons.notes,
                  label: 'Remarks',
                  value: widget.report['remarks'] as String? ??
                      'No remarks provided.',
                ),
                NeoInfoRow(
                  icon: Icons.medication_outlined,
                  label: 'Prescription / treatment plan',
                  value: widget.report['prescription'] as String? ??
                      'No prescription provided.',
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _isExporting ? null : () => _savePdf(context),
                  icon: _isExporting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.picture_as_pdf),
                  label: Text(
                    _isExporting ? 'PREPARING PDF…' : 'SAVE / SHARE PDF',
                  ),
                ),
              ],
            ),
    );
  }
}
