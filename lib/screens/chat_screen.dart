// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatScreen extends StatefulWidget {
  final String doctorId;
  final String patientId;

  const ChatScreen({super.key, required this.doctorId, required this.patientId});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late String _currentUserId;
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = _auth.currentUser;
    if (user != null) {
      _currentUserId = user.uid;
    }
  }

  // Function to send a message
  Future<void> _sendMessage() async {
    if (_messageController.text.isNotEmpty) {
      final message = _messageController.text;
      final timestamp = FieldValue.serverTimestamp();

      // Store message in Firestore under the corresponding chat document
      await FirebaseFirestore.instance.collection('chats').add({
        'patientId': widget.patientId,
        'doctorId': widget.doctorId,
        'senderId': _currentUserId,
        'message': message,
        'timestamp': timestamp,
        'messageType': 'text', // Assuming all messages are text for now
      });

      _messageController.clear();
    }
  }

  // Function to fetch chat messages from Firestore
  Stream<List<Map<String, dynamic>>> _fetchMessages() {
    return FirebaseFirestore.instance
        .collection('chats')
        .where('doctorId', isEqualTo: widget.doctorId)
        .where('patientId', isEqualTo: widget.patientId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => doc.data()).toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat with Doctor'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _fetchMessages(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final messages = snapshot.data ?? [];

                return ListView.builder(
                  reverse: true, // To show the most recent message at the bottom
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final senderId = message['senderId'];
                    final messageText = message['message'];
                    final timestamp = message['timestamp'] as Timestamp;
                    final formattedTime = timestamp.toDate().toString();

                    return ListTile(
                      title: Text(senderId == _currentUserId ? 'You' : 'Doctor'),
                      subtitle: Text(messageText),
                      trailing: Text(formattedTime),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Type your message...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
