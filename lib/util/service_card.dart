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
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          title: Text(service.name),
          subtitle: Text(service.description),
          trailing: Text('PKR ${service.price}',style: TextStyle(color: Colors.green),),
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
