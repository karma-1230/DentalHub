import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceManageScreen extends StatefulWidget {
  const ServiceManageScreen({super.key});

  @override
  _ServiceManageScreenState createState() => _ServiceManageScreenState();
}

class _ServiceManageScreenState extends State<ServiceManageScreen> {
  final TextEditingController _serviceNameController = TextEditingController();
  final TextEditingController _serviceDescController = TextEditingController();
  final TextEditingController _servicePriceController = TextEditingController();
  String? _selectedDoctorId;

  Future<void> _addService() async {
    final serviceName = _serviceNameController.text.trim();
    final serviceDesc = _serviceDescController.text.trim();
    final servicePrice = double.tryParse(_servicePriceController.text) ?? 0.0;

    if (serviceName.isEmpty ||
        serviceDesc.isEmpty ||
        servicePrice <= 0 ||
        _selectedDoctorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please fill all fields with valid values.')),
      );
      return;
    }

    String newServiceId =
        FirebaseFirestore.instance.collection('services').doc().id;
    await FirebaseFirestore.instance
        .collection('services')
        .doc(newServiceId)
        .set({
      'id': newServiceId,
      'name': serviceName,
      'description': serviceDesc,
      'price': servicePrice,
      'doctorId': _selectedDoctorId, // Store the doctor ID here
    });

    _serviceNameController.clear();
    _serviceDescController.clear();
    _servicePriceController.clear();
    _selectedDoctorId = null; // Reset doctor selection
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Service added successfully.')),
    );
  }

  Future<void> _removeService(String serviceId) async {
    await FirebaseFirestore.instance
        .collection('services')
        .doc(serviceId)
        .delete();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Service removed successfully.')),
    );
  }

  Future<void> _editService(
      String serviceId, String name, String description, double price) async {
    final newDesc = _serviceDescController.text.trim();
    final newPrice = double.tryParse(_servicePriceController.text) ?? price;

    await FirebaseFirestore.instance
        .collection('services')
        .doc(serviceId)
        .update({
      'description': newDesc.isNotEmpty ? newDesc : description,
      'price': newPrice > 0 ? newPrice : price,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Service updated successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Services'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () async {
                await showDialog<void>(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: const Text('Add New Service'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextField(
                              controller: _serviceNameController,
                              decoration: const InputDecoration(
                                  labelText: 'Service Name'),
                            ),
                            TextField(
                              controller: _serviceDescController,
                              decoration: const InputDecoration(
                                  labelText: 'Description'),
                            ),
                            TextField(
                              controller: _servicePriceController,
                              decoration:
                                  const InputDecoration(labelText: 'Price'),
                              keyboardType: TextInputType.number,
                            ),
                            // Dropdown to select doctor
                            FutureBuilder<QuerySnapshot>(
                              future: FirebaseFirestore.instance
                                  .collection('doctors')
                                  .get(),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const CircularProgressIndicator();
                                }
                                if (snapshot.hasError) {
                                  return Text('Error: ${snapshot.error}');
                                }

                                final doctors = snapshot.data?.docs ?? [];
                                if (doctors.isEmpty) {
                                  return const Text("No doctors available.");
                                }

                                // Initialize _selectedDoctorId if not set
                                _selectedDoctorId ??= doctors.first.id;

                                return StatefulBuilder(
                                  builder: (context, setStateDropdown) {
                                    return DropdownButton<String>(
                                      value: _selectedDoctorId,
                                      hint: const Text('Select Doctor'),
                                      onChanged: (String? newValue) {
                                        setStateDropdown(() {
                                          _selectedDoctorId = newValue!;
                                        });
                                      },
                                      items: doctors
                                          .map<DropdownMenuItem<String>>((doc) {
                                        final doctorName = doc[
                                            'fName']; // Assuming 'fName' stores the name
                                        final doctorId = doc.id;
                                        return DropdownMenuItem<String>(
                                          value: doctorId,
                                          child: Text(doctorName),
                                        );
                                      }).toList(),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () async {
                              await _addService();
                              Navigator.of(context).pop();
                            },
                            child: const Text('Add'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                        ],
                      );
                    });
              },
              child: const Text('Add Service'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('services')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final services = snapshot.data?.docs ?? [];
                  if (services.isEmpty) {
                    return const Center(child: Text('No services available.'));
                  }
                  return ListView.builder(
                    itemCount: services.length,
                    itemBuilder: (context, index) {
                      final serviceData =
                          services[index].data() as Map<String, dynamic>;
                      final serviceId = services[index].id;
                      final serviceName =
                          serviceData['name'] ?? 'Unknown Service';
                      final serviceDesc =
                          serviceData['description'] ?? 'No description';
                      final servicePrice = serviceData['price'] ?? 0.0;

                      return ListTile(
                        title: Text(serviceName),
                        subtitle: Text(
                            '$serviceDesc - \$${servicePrice.toStringAsFixed(2)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () {
                                _serviceDescController.text = serviceDesc;
                                _servicePriceController.text =
                                    servicePrice.toString();
                                showDialog<void>(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        title: const Text('Edit Service'),
                                        content: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            TextField(
                                              controller:
                                                  _serviceDescController,
                                              decoration: const InputDecoration(
                                                  labelText: 'Description'),
                                            ),
                                            TextField(
                                              controller:
                                                  _servicePriceController,
                                              decoration: const InputDecoration(
                                                  labelText: 'Price'),
                                              keyboardType:
                                                  TextInputType.number,
                                            ),
                                          ],
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () async {
                                              await _editService(
                                                  serviceId,
                                                  serviceName,
                                                  serviceDesc,
                                                  servicePrice);
                                              Navigator.of(context).pop();
                                            },
                                            child: const Text('Save'),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(context).pop(),
                                            child: const Text('Cancel'),
                                          ),
                                        ],
                                      );
                                    });
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _removeService(serviceId),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
