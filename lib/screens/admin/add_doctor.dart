// ignore_for_file: use_build_context_synchronously
import 'dart:developer';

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
  String _selectedGender = '';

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
            'id': doc.id,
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
    if (_formKey.currentState == null || !_formKey.currentState!.validate()) {
      return;
    }
    _formKey.currentState!.save();

    if (_selectedServices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one service.')),
      );
      return;
    }

    final String randomPassword = generateRandomPassword();

    // Show generated password dialog for confirmation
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
        gender: _selectedGender,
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
        gender: _selectedGender,
        isDoctor: newDoctor.isDoctor,
        isAdmin: newDoctor.isAdmin,
        createdAt: newDoctor.createdAt,
        updatedAt: newDoctor.updatedAt,
        address: newDoctor.address,
        phoneNumber: newDoctor.phoneNumber,
        services: List<String>.from(_selectedServices),
      );

      log("Selected Services before saving: ${newDoc.toJson()}");

      await FirebaseFirestore.instance
          .collection('users')
          .doc(newDoctor.id)
          .set(newDoctor.toJson());
      await FirebaseFirestore.instance
          .collection('doctors')
          .doc(newDoc.id)
          .set(newDoc.toJson());

      _formKey.currentState?.reset();
      _selectedServices.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Doctor account created successfully')),
      );

      Navigator.of(context).pop(); // Navigate back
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
    Widget? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        decoration: InputDecoration(
          prefixIcon: icon,
          hintText: label,
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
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
      appBar: AppBar(backgroundColor: Color(0xff8968CD),
      toolbarHeight: 32,),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    return Stack(
      children: [
        // Gradient background with header text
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
          child: const Align(
            alignment: Alignment.topCenter,
            child: Text(
              "Add a Doctor",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        // Positioned container for the form with rounded top corners
        Positioned(
          top: 80,
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    const SizedBox(height: 20),
                    const Text(
                      "Enter the following details",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // First & Last Name fields in a row
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            label: 'First Name',
                            onSaved: (value) => _firstName = value!.trim(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildTextField(
                            label: 'Last Name',
                            onSaved: (value) => _lastName = value!.trim(),
                          ),
                        ),
                      ],
                    ),
                    _buildTextField(
                      label: 'Email',
                      icon: const Icon(Icons.email),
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
                      icon: const Icon(Icons.home),
                      onSaved: (value) => _address = value!.trim(),
                    ),
                    _buildTextField(
                      label: 'Phone Number',
                      icon: const Icon(Icons.phone),
                      keyboardType: TextInputType.phone,
                      onSaved: (value) => _phoneNumber = value!.trim(),
                    ),
                    const SizedBox(height: 20),
                    // Gender selection
                    Row(
                      children: [
                        Container(
                          height: 50,
                          width: 116,
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(14),
                              bottomLeft: Radius.circular(14),
                            ),
                            border: Border.all(color: Colors.black),
                          ),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ImageIcon(
                                    AssetImage("assets/images/gender.png")),
                                const SizedBox(width: 5),
                                const Text("Gender:"),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 3),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black),
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _selectedGender = 'Male';
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _selectedGender == 'Male'
                                  ? Colors.deepPurple
                                  : Colors.transparent,
                              fixedSize: const Size(125, 48),
                              shape: const BeveledRectangleBorder(),
                              elevation: 0,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.boy_sharp,
                                  color: _selectedGender == 'Male'
                                      ? Colors.white
                                      : Colors.black,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  "Male",
                                  style: TextStyle(
                                    color: _selectedGender == 'Male'
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 3),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black),
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(14),
                              bottomRight: Radius.circular(14),
                            ),
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _selectedGender = 'Female';
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _selectedGender == 'Female'
                                  ? Colors.deepPurple
                                  : Colors.transparent,
                              fixedSize: const Size(125, 48),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(14),
                              bottomRight: Radius.circular(14),
                            ),
                            ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.girl_sharp,
                                  color: _selectedGender == 'Female'
                                      ? Colors.white
                                      : Colors.black,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  "Female",
                                  style: TextStyle(
                                    color: _selectedGender == 'Female'
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Services selection
                    const Text(
                      'Select Services',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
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
                                      _selectedServices.add(service['id']);
                                    } else {
                                      _selectedServices.remove(service['id']);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                    const SizedBox(height: 20),
                    // Submit button
                    ElevatedButton(
                      onPressed: _createDoctor,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        fixedSize: const Size(double.infinity, 60),
                      ),
                      child: const Text(
                        'Create Doctor Account',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
