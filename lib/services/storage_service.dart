import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Koi bhi file upload karke download URL return karta hai.
  /// onProgress se large file ka % milta hai (UI me dikha sakte ho).
  Future<String> uploadFile(
      File file,
      String folder, {
        Function(double progress)? onProgress,
      }) async {
    final ext = file.path.split('.').last;
    final fileName = '${const Uuid().v4()}.$ext';
    final ref = _storage.ref().child('$folder/$fileName');

    final uploadTask = ref.putFile(file);
    uploadTask.snapshotEvents.listen((snap) {
      if (onProgress != null && snap.totalBytes > 0) {
        onProgress(snap.bytesTransferred / snap.totalBytes);
      }
    });

    final snap = await uploadTask;
    return await snap.ref.getDownloadURL();
  }
}
