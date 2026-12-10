import 'package:clinic_app1/screens/patient_data/report_view.dart';
import 'package:clinic_app1/widgets/neo_components.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('MY REPORTS')),
        body: const Center(child: Text('Sign in to view your reports.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('MY REPORTS')),
      body: FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
        future: FirebaseFirestore.instance
            .collection('patient_records')
            .where('patientId', isEqualTo: userId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load reports: ${snapshot.error}'),
              ),
            );
          }

          final reports = snapshot.data?.docs ?? [];
          if (reports.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: const [
                NeoPageHeader(
                  eyebrow: 'Patient portal / records',
                  title: 'No reports yet.',
                  subtitle:
                      'Completed treatment reports will appear here when your doctor adds them.',
                ),
              ],
            );
          }

          return FutureBuilder<List<Map<String, dynamic>>>(
            future: _getServiceNamesForReports(reports),
            builder: (context, serviceSnapshot) {
              if (serviceSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (serviceSnapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Could not load report details: ${serviceSnapshot.error}',
                    ),
                  ),
                );
              }

              final reportDetails = serviceSnapshot.data ?? [];
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const NeoPageHeader(
                    eyebrow: 'Patient portal / records',
                    title: 'Your care history.',
                    subtitle: 'Open a report to review or export its details.',
                  ),
                  const SizedBox(height: 18),
                  for (final report in reportDetails)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.description_outlined),
                        title: Text(
                          (report['serviceName'] as String).toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        subtitle: Text('DATE  /  ${report['date']}'),
                        trailing: const Icon(Icons.arrow_forward),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReportViewScreen(report: report),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _getServiceNamesForReports(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> reports,
  ) async {
    final firestore = FirebaseFirestore.instance;
    return Future.wait(reports.map((reportDoc) async {
      final report = reportDoc.data();
      final appointmentId = report['appointmentId'];
      Map<String, dynamic>? appointment;

      if (appointmentId is String && appointmentId.isNotEmpty) {
        final appointmentDoc =
            await firestore.collection('appointments').doc(appointmentId).get();
        appointment = appointmentDoc.data();
      }

      final serviceId = appointment?['serviceId'];
      var serviceName = 'Unknown service';
      if (serviceId is String && serviceId.isNotEmpty) {
        final serviceDoc =
            await firestore.collection('services').doc(serviceId).get();
        serviceName = serviceDoc.data()?['name'] as String? ?? serviceName;
      }

      return {
        ...report,
        'date': _formatDate(
          appointment?['appointmentTime'] ?? report['createdAt'],
        ),
        'serviceName': serviceName,
      };
    }));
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
}
