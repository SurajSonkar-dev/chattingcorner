import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/group_model.dart';
import '../../models/message_model.dart';
import '../../services/group_service.dart';
import '../../utils/constants.dart';
import '../../utils/colors.dart';

class GroupChatScreen extends StatefulWidget {
  final GroupModel group;

  const GroupChatScreen({super.key, required this.group});

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GroupService _group = GroupService();
  final _searchController = TextEditingController();
  final _messageController = TextEditingController();

  bool _searching = false;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;
    final text = _messageController.text.trim();
    _messageController.clear();

    await FirebaseFirestore.instance
        .collection(AppConstants.groupsCollection)
        .doc(widget.group.id)
        .collection(AppConstants.messagesSubCollection)
        .add({
      'senderId': _auth.currentUser!.uid,
      'text': text,
      'type': 'text',
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'isDeleted': false,
      'deletedFor': [],
    });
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
                  hintText: 'Group me search karo...',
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
                    backgroundImage: widget.group.photoUrl.isNotEmpty
                        ? NetworkImage(widget.group.photoUrl)
                        : null,
                    child: widget.group.photoUrl.isEmpty
                        ? const Icon(Icons.groups, color: Colors.white, size: 20)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(widget.group.name,
                            style: const TextStyle(fontSize: 16)),
                        Text('${widget.group.members.length} members',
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
              ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection(AppConstants.groupsCollection)
                  .doc(widget.group.id)
                  .collection(AppConstants.messagesSubCollection)
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                var docs = snapshot.data!.docs;
                var messages = docs
                    .map((d) =>
                        MessageModel.fromMap(d.data() as Map<String, dynamic>))
                    .toList();

                // Mere liye deleted hide karo
                messages = messages
                    .where(
                        (m) => !m.deletedFor.contains(_auth.currentUser!.uid))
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
                  itemBuilder: (context, i) {
                    final msg = messages[i];
                    return GestureDetector(
                      onLongPress: () {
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
                                      _group.deleteMessage(
                                        groupId: widget.group.id,
                                        myUid: _auth.currentUser!.uid,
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
                                    _group.deleteMessage(
                                      groupId: widget.group.id,
                                      myUid: _auth.currentUser!.uid,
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
                      child: MessageBubble(
                        message: msg,
                        isMe: msg.senderId == _auth.currentUser!.uid,
                      ),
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

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;

  const MessageBubble({super.key, required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isMe ? AppColors.myBubble : AppColors.otherBubble,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          message.text,
          style: const TextStyle(fontSize: 15),
        ),
      ),
    );
  }
}
