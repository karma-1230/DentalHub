import 'package:clinic_app1/screens/patient_data/report_view.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  _ReportsScreenState createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _userId = _auth.currentUser?.uid;
  }

  Future<List<Map<String, dynamic>>> _fetchReports() async {
    if (_userId == null) throw 'User not logged in';

    try {
      final reportsQuerySnapshot = await FirebaseFirestore.instance
          .collection('patient_records')
          .where('patientId', isEqualTo: _userId)
          .get();

      return reportsQuerySnapshot.docs.map((doc) {
        var data = doc.data();
        data['recordId'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw 'Error fetching reports: $e';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Your Reports"), centerTitle: true),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchReports(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final reports = snapshot.data ?? [];
          if (reports.isEmpty) {
            return const Center(child: Text('No reports available.'));
          }
          return ListView.builder(
            itemCount: reports.length,
            itemBuilder: (context, index) {
              final report = reports[index];
              Timestamp createdAt = report['createdAt'] ?? 'invalid';
              String formattedDate =
                  createdAt.toDate().toString().split(' ')[0];

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title:
                      Text('📌 ${report['reportTitle'] ?? 'Medical Report'}'),
                  subtitle: Text('📅 Date: $formattedDate\n'),
                  onTap: () {
                    // Open detailed report screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReportViewScreen(report: report),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
