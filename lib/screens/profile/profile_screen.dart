import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clinic_app1/models/user.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;
  UserModel? _userModel;
  bool _isEditingEmail = false;
  bool _isEditingPhone = false;
  bool _isEditingAddress = false;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final docSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (docSnapshot.exists) {
        setState(() {
          _userModel = UserModel.fromJson(docSnapshot.data()!);
          _emailController.text = _userModel!.email;
          _phoneController.text = _userModel!.phoneNumber;
          _addressController.text = _userModel!.address;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text("My Profile",style: TextStyle(fontWeight: FontWeight.w800,),),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: "Settings",
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _userModel == null
              ? const Center(child: Text("No profile data available"))
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 90,
                            backgroundImage: (_userModel!.gender == "Female")
                                ? (_userModel!.isDoctor || _userModel!.isAdmin)
                                    ? AssetImage("assets/images/dentist_F.png")
                                    : AssetImage("assets/images/Patient_F.png")
                                : (_userModel!.gender == "Male")
                                    ? (_userModel!.isDoctor || _userModel!.isAdmin)
                                        ? AssetImage("assets/images/dentist_M.png")
                                        : AssetImage("assets/images/Patient_M.png")
                                    : null,
                            backgroundColor: Colors.grey[300],
                            child: (_userModel!.gender != "Female" &&
                                    _userModel!.gender != "Male")
                                ? const Icon(Icons.person, size: 50)
                                : null,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _userModel!.fullName,
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Icon(Icons.email),
                              const SizedBox(width: 8),
                              Text("Email:", style: TextStyle(fontWeight: FontWeight.w700),),
                            ],
                          ),
                          _buildEditableField(
                            fieldKey: 'email',
                            label: _userModel!.email.toString(),
                            controller: _emailController,
                            isEditing: _isEditingEmail,
                            onEdit: () {
                              setState(() {
                                _isEditingEmail = !_isEditingEmail;
                              });
                            },
                          ),
                            Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Icon(Icons.phone),
                              const SizedBox(width: 8),
                              Text("Phone Number:", style: TextStyle(fontWeight: FontWeight.w700),),
                            ],
                          ),
                          _buildEditableField(
                            fieldKey: 'phoneNumber',
                            label: "Phone",
                            controller: _phoneController,
                            isEditing: _isEditingPhone,
                            onEdit: () {
                              setState(() {
                                _isEditingPhone = !_isEditingPhone;
                              });
                            },
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Icon(Icons.home),
                              const SizedBox(width: 8),
                              Text("Address:", style: TextStyle(fontWeight: FontWeight.w700),),
                            ],
                          ),
                          _buildEditableField(
                            fieldKey: 'address',
                            label: "Address",
                            controller: _addressController,
                            isEditing: _isEditingAddress,
                            onEdit: () {
                              setState(() {
                                _isEditingAddress = !_isEditingAddress;
                              });
                            },
                          ),
                          Row(
                                children: [
                                  ImageIcon(AssetImage("assets/images/gender.png")),
                                  const SizedBox(width: 8),
                                  const Text("Gender:", style: TextStyle(fontWeight: FontWeight.w700),),
                                ],
                              ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: 
                            _buildEditableGenderField()),
                      
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
Widget _buildEditableField({
  required String label,
  required TextEditingController controller,
  required bool isEditing,
  required VoidCallback onEdit,
  required String fieldKey,
}) {
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: Colors.grey[200],
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            enabled: isEditing,
            decoration: InputDecoration(
              hintText: label,
              border: InputBorder.none,
            ),
          ),
        ),
        IconButton(
          icon: Icon(isEditing ? Icons.check : Icons.edit, color: Colors.purple),
          onPressed: () {
            if (isEditing) {
              _updateUserProfile(fieldKey, controller.text);
            }
            onEdit();
          },
        ),
      ],
    ),
  );
}


Future<void> _updateUserProfile(String field, String newValue) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
      field: newValue,
    });
    
  }
}


Widget _buildEditableGenderField() {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 0),
   // margin: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(
      color: Colors.grey[200],
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
         Container(
           decoration: BoxDecoration(border: Border.all(color: Colors.black), borderRadius: BorderRadius.all(Radius.circular(7))),
           child: TextButton(
             onPressed: () => _updateUserProfile("gender", "Male"),
             style: TextButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
               fixedSize: Size(105, 48),
               backgroundColor: _userModel!.gender == 'Male'
                   ? Colors.purple
                   : Colors.transparent,
               foregroundColor: _userModel!.gender == 'Male'
                   ? Colors.white
                   : Colors.black,
               padding: const EdgeInsets.symmetric(horizontal: 16),
             ),
             child: Row(
                   children: [Icon(Icons.boy_sharp, color: _userModel!.gender == 'Male' ? Colors.white : Colors.black,), Text("Male",style: TextStyle(color:_userModel!.gender == 'Male'? Color.fromRGBO(255, 255, 255, 1) : Color.fromRGBO(0, 0, 0, 1)))],),
           ),
         ),
         SizedBox(width: 8),
         Container(
           decoration: BoxDecoration(border: Border.all(color: Colors.black), borderRadius: BorderRadius.all(Radius.circular(7))),
           child: TextButton(
             onPressed: () => _updateUserProfile("gender", "Female"),
             style: TextButton.styleFrom(
               fixedSize: Size(105, 48),
               shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
               backgroundColor: _userModel!.gender == 'Female'
                   ? Colors.purple
                   : Colors.transparent,
               foregroundColor: _userModel!.gender == 'Female'
                   ? Colors.white
                   : Colors.black,
               padding: const EdgeInsets.symmetric(horizontal: 16),
             ),
             child: Row(
                   children: [Icon(Icons.girl_sharp, color: _userModel!.gender == 'Female' ? Colors.white : Colors.black,), Text("Female",style: TextStyle(color:_userModel!.gender == 'Female'? Color.fromRGBO(255, 255, 255, 1) : Color.fromRGBO(0, 0, 0, 1)))],),
             
           ),
         ),
      ],
    ),
  );
 }
}
