import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:chartroom/components/my_textfield.dart';
import '../services/auth/auth_service.dart';
import '../services/chat/chat_services.dart';

class ChatPage extends StatefulWidget {
  final String receiverName;
  final String reciverID;

  const ChatPage({
    super.key,
    required this.receiverName,
    required this.reciverID,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final ChatServices _chatServices = ChatServices();
  final AuthService _authService = AuthService();

  final FocusNode myFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    // Smooth scroll to bottom when keyboard pops up
    myFocusNode.addListener(() {
      if (myFocusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 500), () => scrollDown());
      }
    });

    // Scroll down after a small delay to allow list to load
    Future.delayed(const Duration(milliseconds: 500), () => scrollDown());
  }

  void scrollDown() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(seconds: 1),
        curve: Curves.fastOutSlowIn,
      );
    }
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ================= SEND MESSAGE =================
  void sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    await _chatServices.sendMessage(
      widget.reciverID,
      message,
    );

    _messageController.clear();
    scrollDown();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final String senderID = _authService.getCurrentUser()!.uid;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.grey,
        title: Text(widget.receiverName),
      ),
      body: Column(
        children: [
          // ================= MESSAGE LIST =================
          Expanded(
            child: StreamBuilder(
              stream: _chatServices.getMessages(widget.reciverID, senderID),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text("Error loading messages"));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No messages yet..."));
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    final data = doc.data() as Map<String, dynamic>;

                    // IMPORTANT: Ensure 'senderId' and 'message' match your Firebase keys exactly
                    final bool isCurrentUser = data['senderID'] == senderID;
                    final String message = data['message'] ?? "[Empty Message]";

                    return Container(
                      alignment: isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: isCurrentUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.75,
                              minWidth: 40, // Prevents the "nub" look
                            ),
                            decoration: BoxDecoration(
                              color: isCurrentUser
                                  ? Colors.green
                                  : Colors.blueGrey[400],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              message,
                              style: const TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // ================= USER INPUT =================
          _buildUserInput(),
        ],
      ),
    );
  }

  Widget _buildUserInput() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30, top: 10),
      child: Row(
        children: [
          Expanded(
            child: MyTextfield(
              hintText: "Type a message...",
              obsecureText: false,
              controller: _messageController,
              focusNode: myFocusNode,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 20),
            decoration: const BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_upward, color: Colors.white),
              onPressed: sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}

