// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'package:clinic_app1/screens/navigation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clinic_app1/models/user.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  _SignUpScreenState createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _addressController;
  late TextEditingController _phoneNumberController; // Add this

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _addressController = TextEditingController();
    _phoneNumberController = TextEditingController(); // Initialize this
  }

  Future<void> _signUp() async {
    if (_formKey.currentState!.validate()) {
      if (_passwordController.text != _confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Passwords do not match')),
        );
        return;
      }
      setState(() => _isLoading = true);
      try {
        UserCredential userCredential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        UserModel newUser = UserModel(
          id: userCredential.user!.uid,
          email: _emailController.text.trim(),
          fName: _firstNameController.text.trim(),
          lName: _lastNameController.text.trim(),
          isDoctor: false,
          isAdmin: false,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          address: _addressController.text.trim(),
          phoneNumber:
              _phoneNumberController.text.trim(), // Pass phone number here
        );

        await FirebaseFirestore.instance
            .collection('users')
            .doc(newUser.id)
            .set(newUser.toJson());

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const NavigationPage()),
          (route) => false,
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _addressController.dispose();
    _phoneNumberController.dispose(); // Dispose the controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Other fields...
                const SizedBox(height: 10),
                TextFormField(
                  controller: _emailController, // Add phone number field
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  validator: (value) =>
                      value!.isEmpty ? 'Enter your phone number' : null,
                ),
                TextFormField(
                  controller: _passwordController, // Add phone number field
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  validator: (value) =>
                      value!.isEmpty ? 'Enter your phone number' : null,
                ),
                TextFormField(
                  controller:
                      _confirmPasswordController, // Add phone number field
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  validator: (value) =>
                      value!.isEmpty ? 'Enter your phone number' : null,
                ),
                TextFormField(
                  controller: _firstNameController, // Add phone number field
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  validator: (value) =>
                      value!.isEmpty ? 'Enter your phone number' : null,
                ),
                TextFormField(
                  controller: _lastNameController, // Add phone number field
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  validator: (value) =>
                      value!.isEmpty ? 'Enter your phone number' : null,
                ),
                TextFormField(
                  controller: _addressController, // Add phone number field
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  validator: (value) =>
                      value!.isEmpty ? 'Enter your phone number' : null,
                ),
                TextFormField(
                  controller: _phoneNumberController, // Add phone number field
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  validator: (value) =>
                      value!.isEmpty ? 'Enter your phone number' : null,
                ),
                const SizedBox(height: 10),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _signUp,
                          child: const Text('Sign Up'),
                        ),
                      ),
                const SizedBox(height: 10),
                Center(
                  child: Row(
                    children: [
                      Text("Already have an account? ",
                          style:
                              TextStyle(decoration: TextDecoration.underline)),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/signin'),
                        child: const Text(
                          'Sign In',
                          style: TextStyle(
                              color: Colors.blue,
                              decoration: TextDecoration.underline),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
