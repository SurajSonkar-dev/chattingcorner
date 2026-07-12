import 'package:flutter/material.dart';
import '../../models/status_model.dart';

class StatusViewScreen extends StatefulWidget {
  final StatusModel status;

  const StatusViewScreen({super.key, required this.status});

  @override
  State<StatusViewScreen> createState() => _StatusViewScreenState();
}

class _StatusViewScreenState extends State<StatusViewScreen> {
  @override
  void initState() {
    super.initState();
    // 5 second baad band kardo (WhatsApp jaisa basic)
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full screen image
          Center(
            child: Image.network(
              widget.status.mediaUrl,
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          // User info top pe
          Positioned(
            top: 60,
            left: 20,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(widget.status.profilePic),
                ),
                const SizedBox(width: 10),
                Text(
                  widget.status.userName,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          // Close button
          Positioned(
            top: 50,
            right: 10,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}
