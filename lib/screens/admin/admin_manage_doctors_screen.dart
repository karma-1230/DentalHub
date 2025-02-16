// ignore_for_file: use_build_context_synchronously

import 'package:clinic_app1/screens/admin/add_doctor.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageDoctorsPage extends StatefulWidget {
  const ManageDoctorsPage({super.key});

  @override
  _ManageDoctorsPageState createState() => _ManageDoctorsPageState();
}

class _ManageDoctorsPageState extends State<ManageDoctorsPage> {
  final CollectionReference doctorsCollection =
      FirebaseFirestore.instance.collection('doctors');

  Future<void> _deleteDoctor(String doctorId, String doctorName) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirm Deletion"),
          content: Text.rich(
  TextSpan(
    children: [
      const TextSpan(
        text: "Are you sure you want to delete\n ",
        style: TextStyle(color: Colors.black),
      ),
      TextSpan(
        text: "Dr. $doctorName",
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.black, // Ensure it's readable
        ),
      ),
    ],
  ),
),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); 
                await doctorsCollection.doc(doctorId).delete();
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(doctorId)
                    .delete();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Doctor deleted successfully")),
                );
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff8968CD),
        toolbarHeight: 32,
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [Color(0xff8968CD), Color(0xff663399)],
              ),
            ),
          ),
          Column(
            children: [
              Container(
                height: 110,
                width: double.infinity,
                padding: const EdgeInsets.only(top: 20, left: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: const [
                    Text("Manage Doctors",
                        style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                  ],
                ),
              ),
              Positioned(
                top: 80,
                left: 0,
                right: 0,
                bottom: 0,
                child: Expanded(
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
                    child: StreamBuilder<QuerySnapshot>(
                      stream: doctorsCollection.snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Center(child: Text("No doctors available"));
                        }
                        return ListView(
                          children: snapshot.data!.docs.map((doc) {
                            Map<String, dynamic> data =
                                doc.data() as Map<String, dynamic>;
                            return buildOptionCard(
                              title: data['fName'] ?? "Unknown",
                              description:
                                  data['specialization'] ?? "No specialization",
                              imagePath: "assets/images/doctors.png",
                              onTap: () => _deleteDoctor(doc.id, data['fName']),
                              deleteIcon: true,
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: SizedBox(
       width: 180, // Adjust width as needed
         height: 55, // Adjust height as needed
          child: FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
            context,
              MaterialPageRoute(builder: (context) => const AddDoctorScreen()),
      );
    },
    backgroundColor: 
    Colors.purple[900],
    //Color(0xff663399), // Match theme color
        label: const Row(
          mainAxisSize: MainAxisSize.min,
            children: [
        Text(
          "Add a Doctor",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600,color: Colors.white),
        ),
        SizedBox(width: 8), // Add spacing
        Icon(Icons.arrow_right,color: Colors.white,),
      ],
    ),
  ),
),
    );
  }

  Widget buildOptionCard({
    required String title,
    required String description,
    required String imagePath,
    required VoidCallback onTap,
    bool deleteIcon = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 100,
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: 
          Colors.purple[900],
          //const Color(0xff663399),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              child: ImageIcon(AssetImage(imagePath), size: 40, color: Colors.white),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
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
            if (deleteIcon)
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: onTap,
              ),
          ],
        ),
      ),
    );
  }
}
