// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'package:clinic_app1/screens/auth_screens/sign_up_screen.dart';
import 'package:clinic_app1/theme/app_theme.dart';
import 'package:clinic_app1/widgets/neo_components.dart';
import 'package:flutter/material.dart';

class InfoScreen extends StatefulWidget {
  const InfoScreen({super.key});

  @override
  _InfoScreenState createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _addressController;
  late TextEditingController _phoneNumberController;
  String? _selectedGender;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _addressController = TextEditingController();
    _phoneNumberController = TextEditingController();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _addressController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      resizeToAvoidBottomInset: true, // Allow keyboard to push content
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 30.0, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NeoPageHeader(
                  eyebrow: 'Create account / 01',
                  title: 'Your details.',
                  subtitle: 'Tell us how to identify and contact you.',
                ),
                const SizedBox(height: 26),
                Text(
                  'YOUR DETAILS',
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 14),

                // First Name & Last Name Fields
                Row(
                  children: [
                    Expanded(
                      child:
                          _buildTextField(_firstNameController, 'First Name'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildTextField(_lastNameController, 'Last Name'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                _buildTextField(_phoneNumberController, 'Phone Number',
                    keyboardType: TextInputType.phone,
                    prefixIcon: Icon(Icons.phone)),
                const SizedBox(height: 10),

                _buildTextField(_addressController, 'Address',
                    prefixIcon: Icon(Icons.home)),
                const SizedBox(height: 15),

                // Gender Selection
                Text("Select Gender:",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedGender = 'Male';
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _selectedGender == 'Male'
                              ? AppTheme.signal
                              : AppTheme.paper,
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(
                              color: AppTheme.ink,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.zero,
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.boy_sharp,
                                color: AppTheme.ink),
                            const SizedBox(width: 5),
                            Text("Male",
                                style: TextStyle(
                                    color: AppTheme.ink,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedGender = 'Female';
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _selectedGender == 'Female'
                              ? AppTheme.signal
                              : AppTheme.paper,
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(
                              color: AppTheme.ink,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.zero,
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.girl_sharp,
                                color: AppTheme.ink),
                            const SizedBox(width: 5),
                            Text("Female",
                                style: TextStyle(
                                    color: AppTheme.ink,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Continue Button
                SizedBox(
                        height: 55,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState!.validate() &&
                                _selectedGender != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SignUpScreen(
                                    firstName: _firstNameController.text.trim(),
                                    lastName: _lastNameController.text.trim(),
                                    address: _addressController.text.trim(),
                                    phoneNumber:
                                        _phoneNumberController.text.trim(),
                                    gender: _selectedGender!,
                                  ),
                                ),
                              );
                            } else if (_selectedGender == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Please select a gender')),
                              );
                            }
                          },
                          child: const Text(
                            'Continue',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                const SizedBox(height: 20),

                // Sign In Link
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Already have an account? ",
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/signin'),
                        child: const Text('Sign In'),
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

  Widget _buildTextField(TextEditingController controller, String label,
      {bool obscureText = false,
      TextInputType? keyboardType,
      Widget? prefixIcon}) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        prefixIcon: prefixIcon,
        hintText: label,
        filled: true,
        fillColor: AppTheme.paper,
        border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
      ),
      validator: (value) {
        final input = value?.trim() ?? '';
        if (input.isEmpty) return 'Enter $label';
        if (label == 'Phone Number' &&
            !RegExp(r'^\+?[\d\s()-]{7,20}$').hasMatch(input)) {
          return 'Enter a valid phone number';
        }
        return null;
      },
    );
  }
}
