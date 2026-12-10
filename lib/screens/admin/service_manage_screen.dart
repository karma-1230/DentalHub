import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clinic_app1/widgets/neo_components.dart';

class ServiceManageScreen extends StatefulWidget {
  const ServiceManageScreen({super.key});

  @override
  _ServiceManageScreenState createState() => _ServiceManageScreenState();
}

class _ServiceManageScreenState extends State<ServiceManageScreen> {
  final TextEditingController _serviceNameController = TextEditingController();
  final TextEditingController _serviceDescController = TextEditingController();
  final TextEditingController _servicePriceController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _serviceNameController.dispose();
    _serviceDescController.dispose();
    _servicePriceController.dispose();
    super.dispose();
  }

  Future<bool> _addService() async {
    final serviceName = _serviceNameController.text.trim();
    final serviceDesc = _serviceDescController.text.trim();
    final servicePrice = double.tryParse(_servicePriceController.text.trim());

    if (serviceName.isEmpty ||
        serviceDesc.isEmpty ||
        servicePrice == null ||
        !servicePrice.isFinite ||
        servicePrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please fill all fields with valid values.')),
      );
      return false;
    }

    setState(() => _isSaving = true);
    try {
      final serviceRef =
          FirebaseFirestore.instance.collection('services').doc();
      await serviceRef.set({
        'id': serviceRef.id,
        'name': serviceName,
        'description': serviceDesc,
        'price': servicePrice,
      });

      if (!mounted) return false;
      _serviceNameController.clear();
      _serviceDescController.clear();
      _servicePriceController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service added successfully.')),
      );
      return true;
    } catch (error) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add service: $error')),
      );
      return false;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _removeService(String serviceId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove service?'),
        content: const Text(
          'Existing appointments and reports may still refer to this service.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isSaving = true);
    try {
      await FirebaseFirestore.instance
          .collection('services')
          .doc(serviceId)
          .delete();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service removed successfully.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not remove service: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<bool> _editService(String serviceId) async {
    final newName = _serviceNameController.text.trim();
    final newDesc = _serviceDescController.text.trim();
    final rawPrice = _servicePriceController.text.trim();
    final newPrice = double.tryParse(rawPrice);
    if (newName.isEmpty ||
        newDesc.isEmpty ||
        newPrice == null ||
        !newPrice.isFinite ||
        newPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Enter a name, description, and valid price.')),
      );
      return false;
    }

    setState(() => _isSaving = true);
    try {
      await FirebaseFirestore.instance
          .collection('services')
          .doc(serviceId)
          .update({
        'name': newName,
        'description': newDesc,
        'price': newPrice,
      });
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service updated successfully.')),
      );
      return true;
    } catch (error) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update service: $error')),
      );
      return false;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Services'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const NeoPageHeader(
              eyebrow: 'Catalog / services',
              title: 'Services.',
              subtitle:
                  'Keep clinic offerings, descriptions, and prices current.',
            ),
            ElevatedButton.icon(
              onPressed: _isSaving
                  ? null
                  : () async {
                      await showDialog<void>(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text('Add New Service'),
                              content: SingleChildScrollView(
                                child: Column(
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
                                      decoration: const InputDecoration(
                                          labelText: 'Price'),
                                      keyboardType: TextInputType.number,
                                    ),
                                  ],
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: _isSaving
                                      ? null
                                      : () async {
                                          if (await _addService() &&
                                              context.mounted) {
                                            Navigator.of(context).pop();
                                          }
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
              icon: const Icon(Icons.add),
              label: const Text('ADD SERVICE'),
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
                      final rawPrice = serviceData['price'];
                      final servicePrice = rawPrice is num
                          ? rawPrice.toDouble()
                          : double.tryParse(rawPrice?.toString() ?? '');

                      return Card(
                        child: ListTile(
                          title: Text(serviceName),
                          subtitle: Text(
                            '$serviceDesc - ${servicePrice == null ? 'Price unavailable' : 'PKR ${servicePrice.toStringAsFixed(2)}'}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: _isSaving
                                    ? null
                                    : () {
                                        _serviceNameController.text =
                                            serviceName;
                                        _serviceDescController.text =
                                            serviceDesc;
                                        _servicePriceController.text =
                                            servicePrice?.toString() ?? '';
                                        showDialog<void>(
                                            context: context,
                                            builder: (context) {
                                              return AlertDialog(
                                                title:
                                                    const Text('Edit Service'),
                                                content: SingleChildScrollView(
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      TextField(
                                                        controller:
                                                            _serviceNameController,
                                                        decoration:
                                                            const InputDecoration(
                                                                labelText:
                                                                    'Name'),
                                                      ),
                                                      TextField(
                                                        controller:
                                                            _serviceDescController,
                                                        decoration:
                                                            const InputDecoration(
                                                                labelText:
                                                                    'Description'),
                                                      ),
                                                      TextField(
                                                        controller:
                                                            _servicePriceController,
                                                        decoration:
                                                            const InputDecoration(
                                                                labelText:
                                                                    'Price'),
                                                        keyboardType:
                                                            TextInputType
                                                                .number,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: _isSaving
                                                        ? null
                                                        : () async {
                                                            if (await _editService(
                                                                    serviceId) &&
                                                                context
                                                                    .mounted) {
                                                              Navigator.of(
                                                                      context)
                                                                  .pop();
                                                            }
                                                          },
                                                    child: const Text('Save'),
                                                  ),
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.of(context)
                                                            .pop(),
                                                    child: const Text('Cancel'),
                                                  ),
                                                ],
                                              );
                                            });
                                      },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: _isSaving
                                    ? null
                                    : () => _removeService(serviceId),
                              ),
                            ],
                          ),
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
