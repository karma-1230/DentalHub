// admin_manage_screen.dart
// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminManageScreen extends StatefulWidget {
  const AdminManageScreen({super.key});

  @override
  _AdminManageScreenState createState() => _AdminManageScreenState();
}

class _AdminManageScreenState extends State<AdminManageScreen> {
  final TextEditingController _adminUidController = TextEditingController();
  // Hard-coded admin UID that cannot be removed.
  final String hardCodedAdminUid = "RjjPB98SkRPa6EJaxEwQlH6tJ2p1";

  // Stream of admin documents from the 'admins' collection.
  Stream<QuerySnapshot> get _adminsStream =>
      FirebaseFirestore.instance.collection('admins').snapshots();

  Future<void> _addAdmin() async {
    final newAdminUid = _adminUidController.text.trim();
    if (newAdminUid.isEmpty) return;

    // Check if admin already exists.
    final snapshot = await FirebaseFirestore.instance
        .collection('admins')
        .where('uid', isEqualTo: newAdminUid)
        .get();

    if (snapshot.docs.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Admin already exists.')),
      );
      return;
    }

    await FirebaseFirestore.instance.collection('admins').add({
      'uid': newAdminUid,
    });
    _adminUidController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Admin added successfully.')),
    );
  }

  Future<void> _removeAdmin(String docId, String uid) async {
  // Prevent deletion of the hard-coded admin.
  if (uid == hardCodedAdminUid) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This admin cannot be removed.')),
    );
    return;
  }
  
  // Show a confirmation dialog
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Confirm Deletion"),
          ],
        ),
        content: RichText(text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: "Are you sure you want to delete this admin: \n\n",
                                      style: TextStyle(color: Colors.black,fontSize: 17,fontWeight: FontWeight.w500)
                                    ),
                                    TextSpan(
                                      text: "\t $uid",
                                      style: TextStyle(color: Colors.blue,fontSize: 15,fontWeight: FontWeight.w500)
                                    )
                                  ]
                                )),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      );
    },
  );
  
  if (confirmed != true) return;
  
  // Proceed with deletion if confirmed.
  await FirebaseFirestore.instance.collection('admins').doc(docId).delete();
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Admin removed successfully.')),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 32,
        backgroundColor: const Color(0xff8968CD),
      ),
      body: Stack(
        children: [
          // Full-screen gradient background with header text.
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [Color(0xff8968CD), Color(0xff663399)],
              ),
            ),
            child: const Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(top: 20),
                child: Text(
                  "Manage Admins",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          // White container with rounded top corners for content.
          Positioned(
            top: 80,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    'Current Admins:',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  // Expanded list of admins.
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: _adminsStream,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return Center(
                              child: Text('Error: ${snapshot.error}'));
                        }
                        final admins = snapshot.data?.docs ?? [];
                        if (admins.isEmpty) {
                          return const Center(
                              child: Text('No admins found.'));
                        }
                        return ListView.builder(
                          itemCount: admins.length,
                          itemBuilder: (context, index) {
                            final adminDoc = admins[index];
                            final adminData =
                                adminDoc.data() as Map<String, dynamic>;
                            final uid = adminData['uid'] ?? 'Unknown UID';
                            return Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.black),
                                borderRadius: BorderRadius.circular(14)
                              ),
                              child: ListTile(
                                title: RichText(text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: "Admin UID: \n\n",
                                      style: TextStyle(color: Colors.black,fontSize: 17,fontWeight: FontWeight.w600)
                                    ),
                                    TextSpan(
                                      text: uid,
                                      style: TextStyle(color: Colors.blue,fontSize: 15,fontWeight: FontWeight.w500)
                                    )
                                  ]
                                )),
                                trailing: CircleAvatar(
                                  radius: 20,
                                  child: IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.redAccent),
                                    onPressed: () =>
                                        _removeAdmin(adminDoc.id, uid),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
  label: const Row(
    children: [
      Text("Add an Admin", style: TextStyle(color: Colors.white)),
      SizedBox(width: 10),
      Icon(Icons.add, color: Colors.white),
    ],
  ),
  backgroundColor: Colors.purple[900],
  onPressed: () {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Add new Admin"),
            ],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _adminUidController,
                  decoration: const InputDecoration(
                    labelText: 'Enter new admin UID',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _addAdmin();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    fixedSize: const Size(150, 50),
                  ),
                  child: const Text(
                    'Add Admin',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  },
),
    );
  }
}
