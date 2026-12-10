import 'package:flutter/material.dart';
import 'package:clinic_app1/models/service.dart';
import 'package:clinic_app1/screens/patient_data/create_appointments_screen.dart';

class ServiceCard extends StatelessWidget {
  final ServiceModel service;

  const ServiceCard({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: 2),
        ),
        child: ListTile(
          leading: const Icon(Icons.medical_services_outlined),
          title: Text(
            service.name.toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          subtitle: Text(service.description),
          trailing: Text(
            'PKR ${service.price}',
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: Colors.black,
            ),
          ),
          onTap: () {
            // Navigate to the create appointment screen with the selected service
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CreateAppointmentScreen(service: service),
              ),
            );
          },
        ),
      ),
    );
  }
}
