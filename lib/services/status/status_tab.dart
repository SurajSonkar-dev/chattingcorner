import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/auth_service.dart';
import '../../services/status_service.dart';
import '../../models/status_model.dart';
import '../../utils/colors.dart';
import 'status_view_screen.dart';

class StatusTab extends StatefulWidget {
  const StatusTab({super.key});
  @override
  State<StatusTab> createState() => _StatusTabState();
}

class _StatusTabState extends State<StatusTab> {
  final _auth = AuthService();
  final _status = StatusService();

  void _addStatus() async {
    final picked =
    await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    final me = await _auth.getUser(_auth.uid);
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    await _status.uploadStatus(
      uid: _auth.uid,
      userName: me?.name ?? 'Me',
      file: File(picked.path),
      type: 'image',
    );
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<StatusModel>>(
        stream: _status.statusStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snapshot.data!;
          if (all.isEmpty) {
            return const Center(
              child: Text('Abhi koi status nahi. Apna daalo 👇',
                  style: TextStyle(color: AppColors.textGrey)),
            );
          }
          return ListView.separated(
            itemCount: all.length,
            separatorBuilder: (_, index) => const Divider(height: 1, indent: 80),
            itemBuilder: (context, i) {
              final s = all[i];
              return ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accent, width: 2),
                  ),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundImage: NetworkImage(s.mediaUrl),
                  ),
                ),
                title: Text(s.userName,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${s.viewers.length} views'),
                onTap: () {
                  _status.markViewed(s.id, _auth.uid);
                  Navigator.push(context, MaterialPageRoute(
                      builder: (_) => StatusViewScreen(status: s)));
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addStatus,
        child: const Icon(Icons.add_a_photo),
      ),
    );
  }
}
