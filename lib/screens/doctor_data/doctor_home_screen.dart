// ignore_for_file: use_build_context_synchronously

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clinic_app1/models/user.dart';
import 'package:clinic_app1/screens/auth_screens/sign_in_screen.dart';
import 'package:clinic_app1/screens/admin/admin_home_screen.dart';
import 'package:clinic_app1/screens/doctor_data/records_screen.dart';
import 'package:clinic_app1/screens/reports_screen.dart';
import 'package:clinic_app1/util/blog_card.dart';

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({super.key});

  @override
  _DoctorHomeScreenState createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen> {
  UserModel? userModel;
  bool _isLoading = true;
  final String adminUid = "RjjPB98SkRPa6EJaxEwQlH6tJ2p1";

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
      appBar: AppBar(
        title: const Text('Doctor Home'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const SignInScreen()));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildOptionsRow(),
            const SizedBox(height: 24),
            _buildBlogSection(title: "Medical Services Blogs", dummyBlogs: _dummyMedicalBlogs()),
            const SizedBox(height: 24),
            _buildBlogSection(title: "Doctors Blogs", dummyBlogs: _dummyDoctorBlogs()),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionsRow() {
  List<Map<String, dynamic>> options = [
    {
      'title': 'Patient \nRecords',
      'icon': Icons.people,
      'onTap': () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RecordsScreen()))
    },
    {
      'title': 'Upload \nReports',
      'icon': Icons.upload,
      'onTap': () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ReportsScreen()))
    },
    {
      'title': 'Analytics \n.',
      'icon': Icons.bar_chart,
      'onTap': _showAnalyticsDialog
    },
  ];

  if (userModel != null && userModel!.id == adminUid) {
    options.add({
      'title': 'Admin \nPanel',
      'icon': Icons.admin_panel_settings,
      'onTap': () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminHomeScreen()))
    });
  }

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 25),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: options.map((option) {
          return GestureDetector(
            onTap: option['onTap'],
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue.shade100,
                  ),
                  child: Icon(option['icon'], size: 30, color: Colors.blue),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 80, // Ensures text wraps properly
                  child: Text(
                    option['title'],
                    style: const TextStyle(fontSize: 14),
                    textAlign: TextAlign.center, // Centers the text
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    ),
  );
}

  Widget _buildBlogSection({required String title, required List<Map<String, dynamic>> dummyBlogs}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () {},
                child: const Text('View All'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: dummyBlogs.length,
            itemBuilder: (context, index) {
              final blog = dummyBlogs[index];
              return Padding(
                padding: const EdgeInsets.only(left: 16),
                child: BlogCard(
                  title: blog['title'],
                  icon: blog['icon'],
                  onTap: () {},
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _dummyMedicalBlogs() {
    return [
      {'title': 'Cardiology Advances', 'icon': Icons.favorite},
      {'title': 'Oncology Breakthroughs', 'icon': Icons.local_hospital},
      {'title': 'Pediatrics Innovations', 'icon': Icons.child_care},
    ];
  }

  List<Map<String, dynamic>> _dummyDoctorBlogs() {
    return [
      {'title': 'Interview with Dr. Smith', 'icon': Icons.person},
      {'title': 'A Day in the Life', 'icon': Icons.access_time},
      {'title': 'Work-Life Balance', 'icon': Icons.work},
    ];
  }

  void _showAnalyticsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Analytics'),
        content: const Text('This feature will be available soon.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }
}
