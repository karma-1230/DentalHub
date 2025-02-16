// signup_screen2.dart (The new screen for email/password):
import 'package:clinic_app1/screens/navigation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clinic_app1/models/user.dart';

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
      try {
        UserCredential userCredential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        UserModel newUser = UserModel(
          id: userCredential.user!.uid, // Use the UID from Firebase Auth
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
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Enter your details to Sign-up",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 100),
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
                          style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.all<Color>(
                                  Colors.purple)),
                          onPressed: _signUp,
                          child: const Text(
                            'Sign Up',
                            style: TextStyle(
                                color: Color.fromARGB(255, 255, 255, 255),
                                fontSize: 20),
                          ),
                        ),
                      ),
                const SizedBox(height: 150), // Spacing after the button
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Already have an account? ",
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/signin'),
                        child: const Text(
                          'Sign In',
                          style: TextStyle(
                            color: Colors.purple,
                            fontWeight: FontWeight.w700,
                          ),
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
        fillColor: Colors.grey[300],
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14))),
      ),
      validator: (value) =>
          value == null || value.isEmpty ? 'Enter $label' : null,
    );
  }
}