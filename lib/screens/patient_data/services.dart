import 'package:clinic_app1/models/service.dart';
import 'package:clinic_app1/util/service_card.dart';
import 'package:clinic_app1/widgets/neo_components.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ServiceListScreen extends StatefulWidget {
  const ServiceListScreen({super.key, required this.title});

  final String title;

  @override
  State<ServiceListScreen> createState() => _ServiceListScreenState();
}

class _ServiceListScreenState extends State<ServiceListScreen> {
  late final Future<QuerySnapshot<Map<String, dynamic>>> _services =
      FirebaseFirestore.instance.collection('services').get();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title.toUpperCase())),
      body: FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
        future: _services,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load services: ${snapshot.error}'),
              ),
            );
          }

          final docs = snapshot.data?.docs ?? [];
          final services = docs
              .map((doc) => ServiceModel.fromMap({
                    ...doc.data(),
                    'id': doc.data()['id'] ?? doc.id,
                  }))
              .toList();
          if (services.isEmpty) {
            return const Center(child: Text('No services are available yet.'));
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const NeoPageHeader(
                eyebrow: 'Patient portal / services',
                title: 'Choose your care.',
                subtitle: 'Select a service to request an appointment.',
              ),
              const SizedBox(height: 22),
              for (final service in services)
                ServiceCard(service: service),
            ],
          );
        },
      ),
    );
  }
}
