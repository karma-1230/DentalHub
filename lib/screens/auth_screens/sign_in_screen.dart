// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'package:clinic_app1/screens/auth_screens/forgot_password.dart';
import 'package:clinic_app1/screens/auth_screens/info_screen.dart.dart';
import 'package:clinic_app1/screens/navigation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  _SignInScreenState createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  Future<void> _signIn() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        UserCredential userCredential =
            await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        User? user = userCredential.user;
        if (user != null) {
          DocumentSnapshot userDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

          if (userDoc.exists) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => NavigationPage()),
              (route) => false,
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('User data not found')),
            );
          }
        }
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      //backgroundColor: Colors.grey[200],
      
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30.0,vertical: 90),
        
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Welcome Back!",style: TextStyle(fontSize: 40,fontWeight: FontWeight.w700),),
                  ],
                ),
                SizedBox(height: 05,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Enter your credentials to login",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500),),
                  ],
                ),
                SizedBox(height: 100,),
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    hintText: "Email",
                    filled: true,
                    fillColor: Colors.grey[300],
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14)))),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Enter an email' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration:  InputDecoration(
                    hintText: "Password",
                    filled: true,
                    fillColor: Colors.grey[300],
                    prefixIcon: Icon(Icons.password),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(14)))),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Enter a password' : null,
                ),
                 SizedBox(height: 10),
                _isLoading
                    ?  Center(child: CircularProgressIndicator())
                    : SizedBox(
                      height: 59,
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ButtonStyle(backgroundColor: WidgetStateProperty.all<Color>(Colors.purple)),
                          onPressed: _signIn,
                          child: const Text('Sign In',style: TextStyle(color: Color.fromARGB(255, 255, 255, 255),fontSize: 20),),
                        ),
                      ),
                SizedBox(height: 70,),
                Center(
                  child: GestureDetector(child: Text("Forgot Password?",style: TextStyle(color: Color.fromRGBO(165, 5, 240, 1),fontSize: 15,fontWeight: FontWeight.w700),), onTap: (){Navigator.push(context, MaterialPageRoute(builder: (context) => ForgotPasswordScreen(),));},),
                ),
                const SizedBox(height: 100),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Dont have an Account? ",style: TextStyle(fontWeight: FontWeight.w500),),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => InfoScreen(),)),
                        child: const Text(
                          'Sign Up Now!',
                          style: TextStyle(
                              color: Colors.purple,
                              fontWeight: FontWeight.w700),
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
