import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';
import '../utils/constants.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String getChatId(String uid1, String uid2) {
    List<String> ids = [uid1, uid2];
    ids.sort();
    return ids.join('_');
  }

  /// Media/file message bhejo (image, video, pdf, song, koi bhi file).
  Future<void> sendMediaMessage({
    required String myUid,
    required String otherUid,
    required String mediaUrl,
    required MessageType type,
    String fileName = '',
    int fileSize = 0,
  }) async {
    final chatId = getChatId(myUid, otherUid);
    final msgRef = _db
        .collection(AppConstants.chatsCollection)
        .doc(chatId)
        .collection(AppConstants.messagesSubCollection)
        .doc();

    final message = MessageModel(
      id: msgRef.id,
      senderId: myUid,
      text: fileName,
      type: type,
      mediaUrl: mediaUrl,
      fileName: fileName,
      fileSize: fileSize,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );

    await msgRef.set(message.toMap());

    final preview = switch (type) {
      MessageType.image => '📷 Photo',
      MessageType.video => '🎥 Video',
      MessageType.audio => '🎵 Audio',
      MessageType.file => '📎 $fileName',
      _ => 'Media',
    };

    await _db.collection(AppConstants.chatsCollection).doc(chatId).set({
      'users': [myUid, otherUid],
      'lastMessage': preview,
      'lastMessageTime': message.timestamp,
    }, SetOptions(merge: true));
  }

  /// Message DELETE karo. forEveryone=true to sabke liye hatega,
  /// warna sirf mere liye (deletedFor me mera uid add).
  Future<void> deleteMessage({
    required String myUid,
    required String otherUid,
    required String messageId,
    bool forEveryone = false,
  }) async {
    final chatId = getChatId(myUid, otherUid);
    final ref = _db
        .collection(AppConstants.chatsCollection)
        .doc(chatId)
        .collection(AppConstants.messagesSubCollection)
        .doc(messageId);

    if (forEveryone) {
      // Text hata do, "deleted" mark karo (WhatsApp jaisa)
      await ref.update({
        'text': '🚫 Ye message delete kar diya gaya',
        'type': 'text',
        'mediaUrl': '',
        'isDeleted': true,
      });
    } else {
      await ref.update({
        'deletedFor': FieldValue.arrayUnion([myUid]),
      });
    }
  }
}
