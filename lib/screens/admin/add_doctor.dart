// admin_manage_doctors_screen.dart
// ignore_for_file: use_build_context_synchronously

import 'package:clinic_app1/models/user.dart';
import 'package:clinic_app1/services/firestore_service.dart';
import 'package:clinic_app1/util/password_generator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class AdminManageDoctorsScreen extends StatefulWidget {
  const AdminManageDoctorsScreen({super.key});

  @override
  _AdminManageDoctorsScreenState createState() =>
      _AdminManageDoctorsScreenState();
}

class _AdminManageDoctorsScreenState extends State<AdminManageDoctorsScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _firestoreService = FirestoreService();

  // Form field variables
  String _firstName = '';
  String _lastName = '';
  String _email = '';
  String _address = '';
  String _phoneNumber = '';

  bool _isLoading = false;

  Future<void> _createDoctor() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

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

    // Abort if dialog was dismissed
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
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        address: _address,
        phoneNumber: _phoneNumber,
      );

      await _firestoreService.addUser(newDoctor);
      _formKey.currentState!.reset();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Doctor account created successfully')),
      );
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
            (value) => value?.trim().isEmpty ?? true ? '$label is required' : null,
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
      body: Padding(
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
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Phone number is required';
                        }
                        if (!RegExp(r'^[+]*[(]{0,1}[0-9]{1,4}[)]{0,1}[-\s\./0-9]*$')
                            .hasMatch(value)) {
                          return 'Enter a valid phone number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _createDoctor,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Create Doctor Account',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}