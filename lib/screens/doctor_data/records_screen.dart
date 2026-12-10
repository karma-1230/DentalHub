import 'package:clinic_app1/models/patient.dart';
import 'package:clinic_app1/widgets/neo_components.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  List<Map<String, Object>> _patientVisits = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _fetchPatientsForDoctor();
  }

  Future<void> _fetchPatientsForDoctor() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      if (mounted) {
        setState(() {
          _loadError = 'Sign in to view your completed visits.';
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final appointments = await FirebaseFirestore.instance
          .collection('appointments')
          .where('doctorId', isEqualTo: currentUser.uid)
          .where('status', isEqualTo: 'Completed')
          .get();
      final visits = await Future.wait(appointments.docs.map((appointment) async {
        final data = appointment.data();
        final patientId = data['userId'];
        final serviceId = data['serviceId'];
        if (patientId is! String || patientId.isEmpty) return null;

        final patientDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(patientId)
            .get();
        final patientData = patientDoc.data();
        if (patientData == null) return null;

        var serviceName = 'Unknown service';
        if (serviceId is String && serviceId.isNotEmpty) {
          final serviceDoc = await FirebaseFirestore.instance
              .collection('services')
              .doc(serviceId)
              .get();
          serviceName = serviceDoc.data()?['name'] as String? ?? serviceName;
        }

        return <String, Object>{
          'patient': PatientModel.fromJson(patientData),
          'serviceName': serviceName,
        };
      }));

      if (!mounted) return;
      setState(() {
        _patientVisits = visits.whereType<Map<String, Object>>().toList();
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load completed visits: $error';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('COMPLETED VISITS')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_loadError!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _isLoading = true;
                              _loadError = null;
                            });
                            _fetchPatientsForDoctor();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('RETRY'),
                        ),
                      ],
                    ),
                  ),
                )
              : _patientVisits.isEmpty
                  ? const Center(child: Text('No completed visits yet.'))
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        const NeoPageHeader(
                          eyebrow: 'Doctor workspace / records',
                          title: 'Completed visits.',
                          subtitle: 'Patients and services you have treated.',
                        ),
                        const SizedBox(height: 18),
                        for (final visit in _patientVisits)
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.person_outline),
                              title: Text(
                                (visit['patient'] as PatientModel)
                                    .fullName
                                    .trim(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              subtitle: Text(
                                'SERVICE  /  ${visit['serviceName']}',
                              ),
                            ),
                          ),
                      ],
                    ),
    );
  }
}
