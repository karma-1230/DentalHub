// ignore_for_file: use_build_context_synchronously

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
    await FirebaseFirestore.instance.collection('services').doc(newServiceId).set({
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
    final docSnapshot = await FirebaseFirestore.instance
      .collection('services')
      .doc(serviceId)
      .get();

  // Extract the service name from the document data
  final serviceData = docSnapshot.data(); 
  final serviceName = serviceData?['name'] ?? 'Unknown Service';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Confirm Delete"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Are you sure you want to delete the service:",style: TextStyle(fontWeight: FontWeight.w500,fontSize: 17),),
              SizedBox(height: 20,),
              Text(serviceName,style: TextStyle(fontWeight: FontWeight.w600,fontSize: 19,color: Colors.indigo),)
            ],
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true), // Yes
                  child: Row(
                    children: [
                      Icon(Icons.delete,color: Colors.red,),
                      SizedBox(width: 5,),
                      const Text("Delete",style: TextStyle(color: Colors.red,fontWeight: FontWeight.w500,fontSize: 17),),
                      
                    ],
                  ),
                ),
                TextButton(
              onPressed: () => Navigator.of(context).pop(false), // No
              child: Row(
                children: [
                  Icon(Icons.cancel),
                  SizedBox(width: 5,),
                  const Text("Cancel",style: TextStyle(fontWeight: FontWeight.w500,fontSize: 17),),
                  
                ],
            ),
        )
              ],
            ),
            ],
        );
      },
    );

    if (confirmed == true) {
      await FirebaseFirestore.instance
          .collection('services')
          .doc(serviceId)
          .delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service removed successfully.')),
      );
    }
  }

  Future<void> _editService(
      String serviceId, String name, String description, double price) async {
    final newDesc = _serviceDescController.text.trim();
    final newPrice = double.tryParse(_servicePriceController.text) ?? price;

    await FirebaseFirestore.instance.collection('services').doc(serviceId).update({
      'description': newDesc.isNotEmpty ? newDesc : description,
      'price': newPrice > 0 ? newPrice : price,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff8968CD),
    ),
      floatingActionButton: _buildFloatingActionButton(),
      body: _buildBody(),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      backgroundColor: Colors.deepPurple,
      label: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: const [
          Text("Add a Service", style: TextStyle(color: Colors.white)),
          SizedBox(width: 10),
          Icon(Icons.add, color: Colors.white),
        ],
      ),
      onPressed: () async {
        await showDialog<void>(
          context: context,
          builder: (context) => _buildAddServiceDialog(),
        );
      },
    );
  }

  Widget _buildAddServiceDialog() {
    return AlertDialog(
      title: const Text('Add New Service'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 10,),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline),
                  SizedBox(width: 5,),
                  Text("Service Name: ",style: TextStyle(fontWeight: FontWeight.w500),),
                ],
              ),
              SizedBox(height: 5,),
              TextField(
                controller: _serviceNameController,
                decoration: const InputDecoration(hintText: 'Service Name',border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14))
                )),
              ),
            ],
          ),
          SizedBox(height: 10,),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(Icons.description_outlined),
                  SizedBox(width: 5,),
                  Text("Service Description: ",style: TextStyle(fontWeight: FontWeight.w500),),
                ],
              ),
              SizedBox(height: 5,),
              TextField(
                controller: _serviceDescController,
                decoration: const InputDecoration(hintText: 'Description',border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14))
                )),
              ),
            ],
          ),
          SizedBox(height: 10,),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(Icons.price_change_outlined),
                  SizedBox(width: 5,),
                  Text("Service Price: ",style: TextStyle(fontWeight: FontWeight.w500),),
                ],
              ),
              SizedBox(height: 5,),
              TextField(
                controller: _servicePriceController,
                decoration: const InputDecoration(hintText: 'Price',border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14))
                )),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          SizedBox(height: 10,),
          Column(
            children: [
              Row(
                children: [
                  ImageIcon(AssetImage('assets/images/doctors.png')),
                  SizedBox(width: 5,),
                  Text("Select a Doctor: ",style: TextStyle(fontWeight: FontWeight.w600),),
                ],
              ),
              SizedBox(height: 05,),
              Container(
                height: 50,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12)
                ),
                child: _buildDoctorDropdown()),
            ],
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
  }

  Widget _buildDoctorDropdown() {
  return FutureBuilder<QuerySnapshot>(
    future: FirebaseFirestore.instance.collection('doctors').get(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const CircularProgressIndicator();
      }
      if (snapshot.hasError) {
        return Text('Error: ${snapshot.error}');
      }
      final doctors = snapshot.data?.docs ?? [];
      if (doctors.isEmpty) {
        return const Text("No doctors available.");
      }

      return StatefulBuilder(
        builder: (context, setStateDropdown) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonFormField<String>(
              decoration: InputDecoration(
                // Remove internal border since we're using our container decoration
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              isExpanded: true,
              // Use null as the initial value so that the hint shows.
              value: _selectedDoctorId,
              hint: const Text("Select a Doctor"),
              onChanged: (String? newValue) {
                setStateDropdown(() {
                  _selectedDoctorId = newValue;
                });
              },
              items: List.generate(doctors.length, (index) {
                final doc = doctors[index];
                final doctorName = doc['fName'];
                final doctorId = doc.id;
                return DropdownMenuItem<String>(
                  value: doctorId,
                  child: Container(
                    decoration: BoxDecoration(
                      border: index < doctors.length - 1
                          ? const Border(
                              bottom: BorderSide(color: Colors.grey, width: 1),
                            )
                          : null,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(doctorName),
                  ),
                );
              }),
            ),
          );
        },
      );
    },
  );
}

  Widget _buildBody() {
    return Stack(
  children: [
    Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xff8968CD), Color(0xff663399)],
        ),
      ),
      child: const Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.only(top: 0.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Manage Services",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    Positioned(
      top: 80,
      left: 00,
      right: 00,
      bottom: 00,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(topLeft: Radius.circular(14),topRight: Radius.circular(14)),
          color: Colors.white,
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          // If _buildServiceListView() returns a scrollable ListView, no need for extra Column/Expanded here.
          child: _buildServiceListView(),
        ),
      ),
    ),
  ],
);
  }
  Widget _buildServiceListView() {
  return StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance.collection('services').snapshots(),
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
          final serviceData = services[index].data() as Map<String, dynamic>;
          final serviceId = services[index].id;
          final serviceName = serviceData['name'] ?? 'Unknown Service';
          final serviceDesc = serviceData['description'] ?? 'No description';
          final servicePrice = serviceData['price'] ?? 0.0;

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black),
              ),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: RichText(
                  text: TextSpan(
                    style: DefaultTextStyle.of(context)
                        .style
                        .copyWith(fontSize: 18, fontWeight: FontWeight.bold),
                    children: [
                      TextSpan(text: serviceName),
                      const TextSpan(text: "\n"),
                      TextSpan(
                        text: "${servicePrice.toStringAsFixed(2)} PKR",
                        style: const TextStyle(color: Colors.green),
                      ),
                    ],
                  ),
                ),
                
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    serviceDesc,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Edit Icon in a circle
                    _buildCircularIcon(
                      icon: Icons.edit,
                      color: Colors.deepPurpleAccent,
                      onTap: () {
                        _serviceDescController.text = serviceDesc;
                        _servicePriceController.text =
                            servicePrice.toString();
                        showDialog<void>(
                          context: context,
                          builder: (context) => _buildEditServiceDialog(
                              serviceId, serviceName, serviceDesc, servicePrice),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    // Delete Icon in a circle
                    _buildCircularIcon(
                      icon: Icons.delete,
                      color: Colors.red,
                      onTap: () => _removeService(serviceId),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

// Helper method to create a circular icon widget
Widget _buildCircularIcon({
  required IconData icon,
  required Color color,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    child: CircleAvatar(
      radius: 20,
      backgroundColor: Colors.grey[200],
      child: Icon(icon, color: color, size: 18),
    ),
  );
}


  Widget _buildEditServiceDialog(String serviceId, String serviceName,
      String serviceDesc, double servicePrice) {
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Edit Service',style: TextStyle(fontWeight: FontWeight.bold),),
        ],
      ),
      content: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded),
                SizedBox(width: 5,),
                Text("Description: ",style: TextStyle(fontWeight: FontWeight.w500,fontSize: 16),),
              ],
            ),
            SizedBox(height: 05,),
            TextField(
              controller: _serviceDescController,
              decoration: const InputDecoration(hintText: 'Description',border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14))),
              ),
            ),
            SizedBox(height: 10,),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(Icons.price_change_outlined),
                SizedBox(width: 5,),
                Text("Price: ",style: TextStyle(fontWeight: FontWeight.w500,fontSize: 16),),
              ],
            ),
            TextField(
              controller: _servicePriceController,
              decoration: const InputDecoration(hintText: 'Price',border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)))),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await _editService(
                serviceId, serviceName, serviceDesc, servicePrice);
            Navigator.of(context).pop();
          },
          child: const Text('Save'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
