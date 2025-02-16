// ignore_for_file: use_build_context_synchronously

import 'dart:developer';
import 'package:clinic_app1/screens/reports_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clinic_app1/models/user.dart';
import 'package:clinic_app1/screens/doctor_data/records_screen.dart';

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({super.key});

  @override
  _DoctorHomeScreenState createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen> {
  UserModel? userModel;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _getUserDetails();
  }

  Future<void> _getUserDetails() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;
    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
      if (userDoc.exists) {
        setState(() {
          userModel = UserModel.fromJson(userDoc.data()!);
          _isLoading = false;
        });
      }
    } catch (e) {
      log("Error fetching user details: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: Color(0xff663399),
      appBar: AppBar(
        title: const Text("Bukhari's Dentesthetica"),
        centerTitle: true,
        leading: const ImageIcon(AssetImage('assets/images/logo.png')),
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                 borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10),
                  ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xff8968CD), Color(0xff663399)],
                ),
              ),
            ),
            Column(
              children: [
                // First container (Header)
                Container(
                  height: 200,
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 40, left: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("Homepage", style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: Colors.white)),
                      SizedBox(height: 10),
                      Text("Welcome to your dashboard", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: buildOptionsColumn(context),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildOptionCard({
    required String title,
    required String description,
    required String imagePath,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 150,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: const Color(0xff663399),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 35,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              child: ImageIcon(AssetImage(imagePath), size: 40, color: Colors.white),
            ),
            const SizedBox(width: 30),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Usage
  Widget buildOptionsColumn(BuildContext context) {
    return Column(
      children: [
        buildOptionCard(
          title: "Patient Records",
          description: "A complete history of your patients, all in one place.",
          imagePath: "assets/images/patient.png",
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RecordsScreen())),
        ),
        const SizedBox(height: 30),
        buildOptionCard(
          title: "Upload Reports",
          description: "Securely upload and manage patient reports with ease.",
          imagePath: "assets/images/report.png",
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ReportsScreen())),
        ),
      ],
    );
  }
}
