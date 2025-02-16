// ignore_for_file: use_build_context_synchronously

import 'package:clinic_app1/screens/auth_screens/sign_in_screen.dart';
import 'package:clinic_app1/screens/profile/change_password.dart';
import 'package:clinic_app1/screens/profile/contact_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool darkMode = false;

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => SignInScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              
          ListTile(
            title: Row(
              children: [
                Icon(Icons.settings,size: 40,),
                SizedBox(width: 5,),
                const Text(
                  "Settings",
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 30),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // SwitchListTile(
          //   title: Row(
          //     children: const [
          //       Icon(Icons.dark_mode),
          //       Text("Dark Mode",
          //           style:
          //               TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
          //     ],
          //   ),
          //   value: darkMode,
          //   onChanged: (value) {
          //     setState(() {
          //       darkMode = value;
          //     });
          //   },
          // ),
          
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text("Change Password",
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.mail),
            title: const Text("Contact Us",
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactUsPage()),
              );
            },
          ),
            ],
          ),
          Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    fixedSize: Size(200, 60),
                    backgroundColor: Colors.red,
                  ),
                  onPressed: _logout,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Logout", 
                      style: TextStyle(fontSize: 18,
                      color: Color.fromRGBO(255, 255, 255, 1)
                      )
                      ),
                      SizedBox(width: 10,),
                      Icon(Icons.logout,size: 25,color: Colors.white,),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}