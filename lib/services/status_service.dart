import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/status_model.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

class StatusService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final StorageService _storage = StorageService();

  /// Status upload karo (image/video). Media Storage pe jaata hai,
  /// meta Firestore ke 'status' collection me.
  Future<void> uploadStatus({
    required String uid,
    required String userName,
    required File file,
    String type = 'image',
  }) async {
    final url = await _storage.uploadFile(file, 'status');
    final ref = _db.collection(AppConstants.statusCollection).doc();
    final status = StatusModel(
      id: ref.id,
      uid: uid,
      userName: userName,
      mediaUrl: url,
      type: type,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    await ref.set(status.toMap());
  }

  /// Sirf pichle 24 ghante ke status (WhatsApp jaisa).
  Stream<List<StatusModel>> statusStream() {
    final cutoff = DateTime.now()
        .subtract(const Duration(hours: 24))
        .millisecondsSinceEpoch;
    return _db
        .collection(AppConstants.statusCollection)
        .where('timestamp', isGreaterThan: cutoff)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) =>
        snap.docs.map((d) => StatusModel.fromMap(d.data())).toList());
  }

  /// Status dekha to viewer add karo.
  Future<void> markViewed(String statusId, String viewerUid) async {
    await _db
        .collection(AppConstants.statusCollection)
        .doc(statusId)
        .update({
      'viewers': FieldValue.arrayUnion([viewerUid])
    });
  }
}