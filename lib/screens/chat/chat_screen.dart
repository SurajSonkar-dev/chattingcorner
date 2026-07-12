import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/message_model.dart';
import '../../models/user_model.dart';
import '../../services/chat_service.dart';
import '../../utils/colors.dart';
import '../../utils/constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatScreen extends StatefulWidget {
  final UserModel otherUser;

  const ChatScreen({super.key, required this.otherUser});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ChatService _chat = ChatService();
  final _messageController = TextEditingController();
  final _searchController = TextEditingController();
  
  bool _searching = false;
  String _query = '';

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;
    
    final text = _messageController.text.trim();
    _messageController.clear();

    // Logic to send text message via ChatService
    // (Assuming sendTextMessage exists or using Firestore directly for now)
    final chatId = _chat.getChatId(_auth.currentUser!.uid, widget.otherUser.uid);
    await FirebaseFirestore.instance
        .collection(AppConstants.chatsCollection)
        .doc(chatId)
        .collection(AppConstants.messagesSubCollection)
        .add({
      'senderId': _auth.currentUser!.uid,
      'text': text,
      'type': 'text',
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'seen': false,
      'isDeleted': false,
      'deletedFor': [],
    });
  }

  void _startCall() {
    // Navigate to VideoCallScreen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Messages me search karo...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                  fillColor: Colors.transparent,
                ),
                onChanged: (v) => setState(() => _query = v.toLowerCase()),
              )
            : Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white24,
                    backgroundImage: widget.otherUser.profilePic.isNotEmpty
                        ? NetworkImage(widget.otherUser.profilePic)
                        : null,
                    child: widget.otherUser.profilePic.isEmpty
                        ? const Icon(Icons.person, color: Colors.white, size: 20)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(widget.otherUser.name,
                            style: const TextStyle(fontSize: 16)),
                        Text(widget.otherUser.isOnline ? 'online' : 'offline',
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
        actions: _searching
            ? [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() {
                    _searching = false;
                    _query = '';
                    _searchController.clear();
                  }),
                ),
              ]
            : [
                IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () => setState(() => _searching = true)),
                IconButton(
                    icon: const Icon(Icons.videocam), onPressed: _startCall),
                IconButton(icon: const Icon(Icons.call), onPressed: _startCall),
              ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection(AppConstants.chatsCollection)
                  .doc(_chat.getChatId(_auth.currentUser!.uid, widget.otherUser.uid))
                  .collection(AppConstants.messagesSubCollection)
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                var docs = snapshot.data!.docs;
                var messages = docs.map((d) => MessageModel.fromMap(d.data() as Map<String, dynamic>)).toList();

                // Mere liye deleted hide karo
                messages = messages
                    .where((m) => !m.deletedFor.contains(_auth.currentUser!.uid))
                    .toList();
                
                // Search filter
                if (_query.isNotEmpty) {
                  messages = messages
                      .where((m) => m.text.toLowerCase().contains(_query))
                      .toList();
                }

                return ListView.builder(
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    return ListTile(
                      title: Text(msg.text),
                      subtitle: Text(msg.isDeleted ? "Deleted" : ""),
                      onLongPress: () => _showReactionPicker(msg),
                    );
                  },
                );
              },
            ),
          ),
          _messageInput(),
        ],
      ),
    );
  }

  void _showReactionPicker(MessageModel msg) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Reaction options can be added here
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: const Text('Delete message'),
              onTap: () {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  builder: (_) => SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (msg.senderId == _auth.currentUser!.uid)
                          ListTile(
                            leading: const Icon(Icons.delete_forever),
                            title: const Text('Sabke liye delete karo'),
                            onTap: () {
                              _chat.deleteMessage(
                                myUid: _auth.currentUser!.uid,
                                otherUid: widget.otherUser.uid,
                                messageId: msg.id,
                                forEveryone: true,
                              );
                              Navigator.pop(context);
                            },
                          ),
                        ListTile(
                          leading: const Icon(Icons.delete_outline),
                          title: const Text('Mere liye delete karo'),
                          onTap: () {
                            _chat.deleteMessage(
                              myUid: _auth.currentUser!.uid,
                              otherUid: widget.otherUser.uid,
                              messageId: msg.id,
                              forEveryone: false,
                            );
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _messageInput() {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: const InputDecoration(hintText: 'Type a message'),
            ),
          ),
          IconButton(onPressed: _sendMessage, icon: const Icon(Icons.send)),
        ],
      ),
    );
  }
}
