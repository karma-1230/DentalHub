import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clinic_app1/util/service_card.dart';
import 'package:clinic_app1/models/service.dart';

class ServiceListScreen extends StatelessWidget {
  final String title;

  const ServiceListScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 32,
        backgroundColor: Color(0xff8968CD),
      ),
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [Color(0xff8968CD), Color(0xff663399)],
              ),
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          // White container with rounded top corners to hold the service list.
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
              child: FutureBuilder<QuerySnapshot>(
                future: FirebaseFirestore.instance.collection('services').get(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const Center(child: Text('Error loading services.'));
                  }
                  final services = snapshot.data!.docs
                      .map((doc) => ServiceModel.fromMap(
                          doc.data() as Map<String, dynamic>))
                      .toList();
                  if (services.isEmpty) {
                    return const Center(child: Text('No services available.'));
                  }
                  return ListView.builder(
                    itemCount: services.length,
                    itemBuilder: (context, index) {
                      return ServiceCard(service: services[index]);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
