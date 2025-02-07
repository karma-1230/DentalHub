// admin_manage_doctors_screen.dart
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:clinic_app1/models/user.dart';
import 'package:clinic_app1/services/firestore_service.dart';

class AdminManageDoctorsScreen extends StatefulWidget {
  const AdminManageDoctorsScreen({super.key});

  @override
  _AdminManageDoctorsScreenState createState() => _AdminManageDoctorsScreenState();
}

class _AdminManageDoctorsScreenState extends State<AdminManageDoctorsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();
  final _uuid = const Uuid();

  // Form fields
  String _firstName = '';
  String _lastName = '';
  String _email = '';
  String _address = '';
  String _phoneNumber = '';

  bool _isLoading = false;

  // Function to add a doctor using the FirestoreService
  Future<void> _addDoctor() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      setState(() {
        _isLoading = true;
      });

      try {
        // Generate a unique id for the doctor.
        String doctorId = _uuid.v4();

        // Create a new UserModel. The addUser method will detect isDoctor and add to doctors collection.
        final newDoctor = UserModel(
          id: doctorId,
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

        // Show a success message or perform additional actions as needed.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Doctor added successfully!')),
        );

        // Optionally, clear the form fields after successful submission.
        _formKey.currentState!.reset();
      } catch (error) {
        // Handle errors (e.g., display a snackbar)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding doctor: $error')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildTextField({
    required String label,
    required Function(String?) onSaved,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      keyboardType: keyboardType,
      validator: validator ??
          (value) {
            if (value == null || value.isEmpty) {
              return '$label is required';
            }
            return null;
          },
      onSaved: onSaved,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add a Doctor'),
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
                        if (value == null || value.isEmpty) {
                          return 'Email is required';
                        }
                        // A basic email regex check
                        if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                          return 'Please enter a valid email';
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
                    ElevatedButton(
                      onPressed: _addDoctor,
                      child: const Text('Add Doctor'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
