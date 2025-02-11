// ignore_for_file: use_build_context_synchronously
import 'package:clinic_app1/models/doctor.dart';
import 'package:clinic_app1/models/user.dart';
import 'package:clinic_app1/util/password_generator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class AddDoctorScreen extends StatefulWidget {
  const AddDoctorScreen({super.key});

  @override
  _AddDoctorScreenState createState() => _AddDoctorScreenState();
}

class _AddDoctorScreenState extends State<AddDoctorScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form field variables
  String _firstName = '';
  String _lastName = '';
  String _email = '';
  String _address = '';
  String _phoneNumber = '';

  bool _isLoading = false;

  // Service selection
  final List<String> _selectedServices = [];
  List<Map<String, dynamic>> _services = [];
  bool _isFetchingServices = true;

  @override
  void initState() {
    super.initState();
    _fetchServices();
  }

  // Fetch services from Firestore
  Future<void> _fetchServices() async {
    try {
      final querySnapshot =
          await FirebaseFirestore.instance.collection('services').get();
      setState(() {
        _services = querySnapshot.docs.map((doc) {
          return {
            'id': doc.id, // ✅ Ensure 'id' is stored correctly
            'name': doc['name'] ?? 'Unnamed Service',
          };
        }).toList();
        _isFetchingServices = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
      setState(() => _isFetchingServices = false);
    }
  }

  Future<void> _createDoctor() async {
    if (_formKey.currentState == null || !_formKey.currentState!.validate())
      return;
    _formKey.currentState!.save();

    if (_selectedServices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one service.')),
      );
      return;
    }

    final String randomPassword = generateRandomPassword();

    // Show password dialog and wait for confirmation
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (context) => AlertDialog(
        title: const Text('Generated Password'),
        content: Text('The generated password is: $randomPassword'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    FirebaseApp? secondaryApp;
    try {
      secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp',
        options: Firebase.app().options,
      );

      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      final userCredential = await secondaryAuth.createUserWithEmailAndPassword(
        email: _email,
        password: randomPassword,
      );

      final newDoctor = UserModel(
        id: userCredential.user!.uid,
        fName: _firstName,
        lName: _lastName,
        email: _email,
        isDoctor: true,
        isAdmin: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        address: _address,
        phoneNumber: _phoneNumber,
      );

      final newDoc = DoctorModel(
          id: newDoctor.id,
          fName: newDoctor.fName,
          lName: newDoctor.lName,
          email: newDoctor.email,
          isDoctor: newDoctor.isDoctor,
          isAdmin: newDoctor.isAdmin,
          createdAt: newDoctor.createdAt,
          updatedAt: newDoctor.updatedAt,
          address: newDoctor.address,
          phoneNumber: newDoctor.phoneNumber,
          services: List<String>.from(
              _selectedServices) // ✅ Ensuring services are properly stored
          );

      print("Selected Services before saving: ${newDoc.toJson()}");

      await FirebaseFirestore.instance
          .collection('users')
          .doc(newDoctor.id)
          .set(newDoctor.toJson());
      await FirebaseFirestore.instance
          .collection('doctors')
          .doc(newDoc.id)
          .set(newDoc.toJson());

      _formKey.currentState?.reset();
      _selectedServices.clear(); // ✅ Reset selected services

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Doctor account created successfully')),
      );

      Navigator.of(context).pop(); // ✅ Navigate back
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Authentication failed: ${e.message}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
      if (secondaryApp != null) await secondaryApp.delete();
    }
  }

  Widget _buildTextField({
    required String label,
    required void Function(String?) onSaved,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        keyboardType: keyboardType,
        validator: validator ??
            (value) =>
                (value?.trim().isEmpty ?? true) ? '$label is required' : null,
        onSaved: onSaved,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add a Doctor'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      _buildTextField(
                        label: 'First Name',
                        onSaved: (value) => _firstName = value!.trim(),
                      ),
                      _buildTextField(
                        label: 'Last Name',
                        onSaved: (value) => _lastName = value!.trim(),
                      ),
                      _buildTextField(
                        label: 'Email',
                        keyboardType: TextInputType.emailAddress,
                        onSaved: (value) => _email = value!.trim(),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email is required';
                          }
                          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                              .hasMatch(value)) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      _buildTextField(
                        label: 'Address',
                        onSaved: (value) => _address = value!.trim(),
                      ),
                      _buildTextField(
                        label: 'Phone Number',
                        keyboardType: TextInputType.phone,
                        onSaved: (value) => _phoneNumber = value!.trim(),
                      ),
                      const SizedBox(height: 20),
                      const Text('Select Services',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      _isFetchingServices
                          ? const Center(child: CircularProgressIndicator())
                          : Column(
                              children: _services.map((service) {
                                return CheckboxListTile(
                                  title: Text(service['name']),
                                  value:
                                      _selectedServices.contains(service['id']),
                                  onChanged: (bool? selected) {
                                    setState(() {
                                      if (selected == true) {
                                        _selectedServices.add(service[
                                            'id']); // ✅ Store service ID correctly
                                      } else {
                                        _selectedServices.remove(service['id']);
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _createDoctor,
                        child: const Text('Create Doctor Account'),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
