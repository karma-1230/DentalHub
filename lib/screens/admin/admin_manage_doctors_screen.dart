import 'package:clinic_app1/screens/admin/add_doctor.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageDoctorsPage extends StatefulWidget {
  const ManageDoctorsPage({super.key});

  @override
  State<ManageDoctorsPage> createState() => _ManageDoctorsPageState();
}

class _ManageDoctorsPageState extends State<ManageDoctorsPage> {
  final CollectionReference<Map<String, dynamic>> _doctors =
      FirebaseFirestore.instance.collection('doctors');

  Future<void> _setDoctorDisabled(
    String doctorId,
    String doctorName,
    bool disable,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(disable ? 'Deactivate doctor?' : 'Reactivate doctor?'),
        content: Text(
          '${disable ? 'Prevent' : 'Restore'} Dr. $doctorName from signing in?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(disable ? 'Deactivate' : 'Reactivate'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final batch = FirebaseFirestore.instance.batch();
      batch.set(_doctors.doc(doctorId), {'disabled': disable},
          SetOptions(merge: true));
      batch.set(
        FirebaseFirestore.instance.collection('users').doc(doctorId),
        {'disabled': disable},
        SetOptions(merge: true),
      );
      await batch.commit();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            disable ? 'Doctor deactivated.' : 'Doctor reactivated.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not remove doctor: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage doctors')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _doctors.orderBy('fName').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load doctors: ${snapshot.error}'),
              ),
            );
          }

          final doctors = snapshot.data?.docs ?? [];
          if (doctors.isEmpty) {
            return const Center(child: Text('No doctors in the directory yet.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: doctors.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final doctor = doctors[index];
              final firstName = doctor.data()['fName'] as String? ?? '';
              final lastName = doctor.data()['lName'] as String? ?? '';
              final name = '$firstName $lastName'.trim();
              final disabled = doctor.data()['disabled'] == true;
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.medical_services_outlined),
                  title: Text(name.isEmpty ? 'Unnamed doctor' : 'Dr. $name'),
                  subtitle: Text(
                    disabled
                        ? 'DEACTIVATED'
                        : doctor.data()['email'] as String? ?? '',
                  ),
                  trailing: IconButton(
                    tooltip: disabled ? 'Reactivate doctor' : 'Deactivate doctor',
                    icon: Icon(
                      disabled ? Icons.person_add_alt_1 : Icons.person_off,
                    ),
                    onPressed: () =>
                        _setDoctorDisabled(doctor.id, name, !disabled),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddDoctorScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add doctor'),
      ),
    );
  }
}
