// admin_manage_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminManageScreen extends StatefulWidget {
  const AdminManageScreen({Key? key}) : super(key: key);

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
    if (uid == hardCodedAdminUid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This admin cannot be removed.')),
      );
      return;
    }
    await FirebaseFirestore.instance.collection('admins').doc(docId).delete();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Admin removed successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Admins'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Input field for new admin UID.
            TextField(
              controller: _adminUidController,
              decoration: const InputDecoration(
                labelText: 'Enter new admin UID',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _addAdmin,
              child: const Text('Add Admin'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Current Admins:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _adminsStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final admins = snapshot.data?.docs ?? [];
                  if (admins.isEmpty) {
                    return const Center(child: Text('No admins found.'));
                  }
                  return ListView.builder(
                    itemCount: admins.length,
                    itemBuilder: (context, index) {
                      final adminDoc = admins[index];
                      final adminData = adminDoc.data() as Map<String, dynamic>;
                      final uid = adminData['uid'] ?? 'Unknown UID';
                      return ListTile(
                        title: Text('Admin UID: $uid'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _removeAdmin(adminDoc.id, uid),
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
    );
  }
}
