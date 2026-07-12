import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';

class GroupService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Message DELETE karo in Group. forEveryone=true to sabke liye hatega,
  /// warna sirf mere liye (deletedFor me mera uid add).
  Future<void> deleteMessage({
    required String groupId,
    required String myUid,
    required String messageId,
    bool forEveryone = false,
  }) async {
    final ref = _db
        .collection(AppConstants.groupsCollection)
        .doc(groupId)
        .collection(AppConstants.messagesSubCollection)
        .doc(messageId);

    if (forEveryone) {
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
