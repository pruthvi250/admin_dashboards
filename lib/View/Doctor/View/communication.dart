// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commers_admin/View/Doctor/widget/doctor_drawer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Message extends StatefulWidget {
  const Message({super.key});

  @override
  State<Message> createState() => _MessageState();
}

class _MessageState extends State<Message> with TickerProviderStateMixin {
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? selectedEmail;
  String? selectedName;
  List<Map<String, dynamic>> contacts = [];

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    getContacts();
  }

  Future<void> getContacts() async {
    User? user = firebaseAuth.currentUser;
    if (user == null) return;

    QuerySnapshot snapshot = await firestore
        .collection("messages")
        .where("receiverEmail", isEqualTo: user.email)
        .get();

    final uniqueContacts = <String, Map<String, dynamic>>{};

    for (var doc in snapshot.docs) {
      uniqueContacts[doc["senderEmail"]] = {
        "userName": doc["senderName"],
        "userEmail": doc["senderEmail"],
        "lastMessage": doc["text"],
        "timestamp": doc["timestamp"],
      };
    }

    contacts = uniqueContacts.values.toList();
    setState(() {});
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || selectedEmail == null) return;

    User? user = firebaseAuth.currentUser;
    if (user == null) return;

    await firestore.collection("messages").add({
      "senderEmail": user.email,
      "senderName": user.displayName ?? "Doctor",
      "receiverEmail": selectedEmail,
      "receiverName": selectedName,
      "text": _messageController.text.trim(),
      "timestamp": FieldValue.serverTimestamp(),
    });

    _messageController.clear();
  }

  Stream<QuerySnapshot> _chatStream() {
    User? user = firebaseAuth.currentUser;
    if (user == null || selectedEmail == null) {
      return const Stream.empty();
    }

    return firestore
        .collection("messages")
        .orderBy("timestamp", descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    bool isWideScreen = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text("Messages", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      drawer: const DoctorDrawer(currentPage: 'Communication'),
      body: Row(
        children: [
          if (isWideScreen) _buildContactList(),
          Expanded(
            child: selectedEmail == null
                ? _buildEmptyChat()
                : _buildChatView(),
          ),
        ],
      ),
    );
  }

  Widget _buildContactList() {
    return Container(
      width: 350,
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search patients...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                final contact = contacts[index];
                return ListTile(
                  selected: selectedEmail == contact["userEmail"],
                  selectedTileColor: Colors.teal.shade50,
                  onTap: () {
                    setState(() {
                      selectedEmail = contact["userEmail"];
                      selectedName = contact["userName"];
                    });
                  },
                  leading: CircleAvatar(
                    backgroundColor: Colors.teal.shade100,
                    child: Text(
                      contact["userName"].toString()[0],
                      style: const TextStyle(color: Colors.teal),
                    ),
                  ),
                  title: Text(contact["userName"]),
                  subtitle: Text(
                    contact["lastMessage"] ?? "",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatView() {
    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              if (MediaQuery.of(context).size.width < 900)
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => setState(() => selectedEmail = null),
                ),
              CircleAvatar(
                backgroundColor: Colors.teal.shade100,
                child: Text(
                  selectedName?.substring(0, 1) ?? "",
                  style: const TextStyle(color: Colors.teal),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                selectedName ?? "",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _chatStream(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final allMessages = snapshot.data!.docs;

              final chatMessages = allMessages.where((msg) {
                final sender = msg['senderEmail'];
                final receiver = msg['receiverEmail'];
                return (sender == selectedEmail &&
                        receiver == firebaseAuth.currentUser?.email) ||
                    (sender == firebaseAuth.currentUser?.email &&
                        receiver == selectedEmail);
              }).toList();

              return ListView.builder(
                reverse: true,
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: chatMessages.length,
                itemBuilder: (context, index) {
                  final msg = chatMessages[index];
                  final isMe =
                      msg["senderEmail"] == firebaseAuth.currentUser?.email;

                  return Align(
                    alignment:
                        isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isMe
                            ? Colors.teal.shade300
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        msg["text"] ?? "",
                        style: TextStyle(
                          color: isMe ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        _buildInputBar(),
      ],
    );
  }

  Widget _buildInputBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: "Type a message...",
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: Colors.teal,
            child: IconButton(
              onPressed: _sendMessage,
              icon: const Icon(Icons.send, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyChat() {
    return const Center(
      child: Text(
        "Select a patient to start chatting 💬",
        style: TextStyle(color: Colors.grey, fontSize: 16),
      ),
    );
  }
}
