// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'package:clinic_app1/screens/auth_screens/sign_up_screen.dart';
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
  final bool _isLoading = false;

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
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 50),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Center(
                      child: Text(
                        "Create Account",
                        style: TextStyle(
                            fontSize: 40, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Center(
                      child: Text(
                        "Enter your information to continue",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
                Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    SizedBox(
      width: 173,
      child: _buildTextField(_firstNameController, 'First Name'),
    ),
    const SizedBox(width: 5),
    SizedBox(
      width: 173,
      child: _buildTextField(_lastNameController, 'Last Name'),
    ),
  ],
),
SizedBox(height: 10),
                _buildTextField(_phoneNumberController, 'Phone Number',
                    keyboardType: TextInputType.phone, prefixIcon: Icon(Icons.phone)),
                const SizedBox(height: 10),
                _buildTextField(_addressController, 'Address',prefixIcon: Icon(Icons.home)),
                SizedBox(height: 10),
                Row(
              children: [
                Container(height: 50,
                width: 116,
                decoration: BoxDecoration(color: Colors.grey[300],borderRadius: BorderRadius.only(topLeft: Radius.circular(14),bottomLeft: Radius.circular(14)),border: Border.all(color: Colors.black)),
                child: Center(child: Row(
                  children: [
                    ImageIcon(AssetImage("assets/images/gender.png")),
                    Text("Gender:"),
                  ],
                ))),
                SizedBox(width: 02,),
                Container(
                  decoration: BoxDecoration(border: Border.all(color:Colors.black)),
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _selectedGender = 'Male';
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedGender == 'Male' ? Colors.purple : Colors.grey[300], // Highlight selected
                      fixedSize: Size(110, 48),
                      shape: BeveledRectangleBorder(),
                      elevation: 0
                    ),
                    child: Row(children: [Icon(Icons.boy_sharp, color: _selectedGender == 'Male' ? Colors.white : Colors.black), Text("Male", style: TextStyle(color:_selectedGender == 'Male'? Color.fromRGBO(255, 255, 255, 1) : Color.fromRGBO(0, 0, 0, 1)),)],),
                  ),
                ),
                SizedBox(width: 03,),
                Container(
                  decoration: BoxDecoration(border: Border.all(color: Colors.black), borderRadius: BorderRadius.only(topRight: Radius.circular(14),bottomRight: Radius.circular(14))),
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _selectedGender = 'Female';
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedGender == 'Female' ? Colors.purple : Colors.grey[300],
                      fixedSize: Size(115, 48),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius:BorderRadius.only(topRight: Radius.circular(14),bottomRight: Radius.circular(14)))
                    ),
                    child: 
                    Row(
                      children: [Icon(Icons.girl_sharp, color: _selectedGender == 'Female' ? Colors.white : Colors.black,), Text("Female",style: TextStyle(color:_selectedGender == 'Female'? Color.fromRGBO(255, 255, 255, 1) : Color.fromRGBO(0, 0, 0, 1)))],),
                  ),
                ),
              ],
            ),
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
                          onPressed: () {
                            if (_formKey.currentState!.validate() && _selectedGender != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SignUpScreen(
                                    firstName: _firstNameController.text.trim(),
                                    lastName: _lastNameController.text.trim(),
                                    address: _addressController.text.trim(),
                                    phoneNumber: _phoneNumberController.text.trim(),
                                    gender: _selectedGender!,
                                  ),
                                ),
                              );
                            }
                            else if (_selectedGender == null) {

                              
                          }
                        },
                          child: const Text(
                            'Continue',
                            style: TextStyle(
                                color: Color.fromARGB(255, 255, 255, 255),
                                fontSize: 20),
                          ),
                        ),
                      ),
                      SizedBox(height: 100,),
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
      {bool obscureText = false, TextInputType? keyboardType, TextCapitalization?   textCapitalization, Widget? prefixIcon }) {
    return TextFormField(
      textCapitalization: textCapitalization ?? TextCapitalization.none,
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