// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:clinic_app1/screens/admin/admin_manage_doctors_screen.dart';
import 'package:clinic_app1/screens/admin/service_manage_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  _AdminHomeScreenState createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: const Color(0xff663399),
      appBar: AppBar(
        title: const Text("Bukahri's Dentesthetica"),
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
                Container(
                  height: 200,
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 40, left: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("Admin Dashboard", style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: Colors.white)),
                      SizedBox(height: 10),
                      Text("Manage the system efficiently", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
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
              backgroundColor: Colors.white.withValues(alpha:  0.2),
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

  Widget buildOptionsColumn(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 30,),
        buildOptionCard(
          title: "Manage Doctors",
          description: "Add, edit, or remove doctors from the system.",
          imagePath: "assets/images/doctors.png",
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageDoctorsPage())),
        ),
        const SizedBox(height: 30),
        buildOptionCard(
          title: "Manage Services",
          description: "Keep track of clinic services and their availability.",
          imagePath: "assets/images/services.png",
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ServiceManageScreen())),
        ),
      ],
    );
  }
}
