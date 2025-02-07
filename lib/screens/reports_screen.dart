// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  _ReportsScreenState createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? _userId; // Make _userId nullable

  @override
  void initState() {
    super.initState();
    final user = _auth.currentUser;
    if (user != null) {
      _userId = user.uid;
    }
  }

  // Fetch reports from Firestore
  Future<List<Map<String, dynamic>>> _fetchReports() async {
    if (_userId == null) {
      throw 'User not logged in';
    }
    try {
      final reportsQuerySnapshot = await FirebaseFirestore.instance
          .collection('reports')
          .where('patientId', isEqualTo: _userId)
          .get();
      return reportsQuerySnapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      throw 'Error fetching reports: $e';
    }
  }

  // Function to launch the report URL (for PDFs or images)
  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Reports"),
        centerTitle: true,
      ),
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
              final fileUrl = report['fileUrl'] ?? '';
              final description = report['description'] ?? 'No description available';
              final reportType = report['type'] ?? 'Unknown';

              return ListTile(
                title: Text('Report Type: $reportType'),
                subtitle: Text(description),
                trailing: IconButton(
                  icon: const Icon(Icons.download),
                  onPressed: () {
                    if (fileUrl.isNotEmpty) {
                      _launchURL(fileUrl);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('No file available for this report')),
                      );
                    }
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
