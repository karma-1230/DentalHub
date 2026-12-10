// signup_screen2.dart (The new screen for email/password):
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clinic_app1/models/user.dart';
import 'package:clinic_app1/theme/app_theme.dart';
import 'package:clinic_app1/widgets/neo_components.dart';

class SignUpScreen extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String address;
  final String phoneNumber;
  final String gender;

  const SignUpScreen({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.address,
    required this.phoneNumber,
    required this.gender,
  });

  @override
  _SignUpScreenState createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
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
      User? createdUser;
      try {
        UserCredential userCredential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        createdUser = userCredential.user;
        if (createdUser == null) {
          throw StateError('Authentication did not return a user account.');
        }

        UserModel newUser = UserModel(
          id: createdUser.uid,
          email: _emailController.text.trim(),
          fName: widget.firstName,
          lName: widget.lastName,
          gender: widget.gender,
          isDoctor: false,
          isAdmin: false,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          address: widget.address,
          phoneNumber: widget.phoneNumber,
        );

        await FirebaseFirestore.instance
            .collection('users')
            .doc(newUser.id) // Use the UID as the document ID
            .set(newUser.toJson());

        if (!mounted) return;
        Navigator.of(context).popUntil((route) => route.isFirst);
      } on FirebaseAuthException catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message ?? 'Could not create account.')),
        );
      } catch (e) {
        if (createdUser != null) {
          try {
            await createdUser.delete();
          } on FirebaseAuthException catch (cleanupError) {
            await FirebaseAuth.instance.signOut();
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Profile setup failed and account cleanup failed: $cleanupError. Contact the clinic before retrying.',
                ),
              ),
            );
            return;
          }
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CREATE ACCOUNT / 02')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const NeoPageHeader(
                  eyebrow: 'Create account / 02',
                  title: 'Secure your account.',
                  subtitle: 'Use an email and a strong password.',
                ),
                const SizedBox(height: 28),
                _buildTextField(_emailController, 'Email',
                    keyboardType: TextInputType.emailAddress,prefixIcon:Icon(Icons.email)),
                const SizedBox(height: 10),
                _buildTextField(_passwordController, 'Password',
                    obscureText: true,prefixIcon:Icon(Icons.password)),
                const SizedBox(height: 10),
                _buildTextField(_confirmPasswordController, 'Confirm Password',
                    obscureText: true,prefixIcon:Icon(Icons.password) ),
                const SizedBox(height: 20),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SizedBox(
                        height: 59,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _signUp,
                          child: const Text('Create account'),
                        ),
                      ),
                const SizedBox(height: 32),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Already have an account? ",
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/signin'),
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
      {bool obscureText = false, TextInputType? keyboardType, Widget? prefixIcon}) {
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
        if (keyboardType == TextInputType.emailAddress &&
            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(input)) {
          return 'Enter a valid email';
        }
        if (label == 'Password' && input.length < 8) {
          return 'Use at least 8 characters';
        }
        if (label == 'Confirm Password' &&
            input != _passwordController.text) {
          return 'Passwords do not match';
        }
        return null;
      },
    );
  }
}