enum MessageType { text, image, video, audio, file }

class MessageModel {
  final String id;
  final String senderId;
  final String text;
  final MessageType type;
  final String mediaUrl;
  final String fileName; // PDF/song ka naam dikhane ke liye
  final int fileSize; // bytes me (size dikhane ke liye)
  final int timestamp;
  final bool seen;
  final bool isDeleted; // sabke liye delete hua?
  final List<String> deletedFor; // kin ke liye hide hai

  MessageModel({
    required this.id,
    required this.senderId,
    required this.text,
    this.type = MessageType.text,
    this.mediaUrl = '',
    this.fileName = '',
    this.fileSize = 0,
    required this.timestamp,
    this.seen = false,
    this.isDeleted = false,
    this.deletedFor = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'senderId': senderId,
        'text': text,
        'type': type.name,
        'mediaUrl': mediaUrl,
        'fileName': fileName,
        'fileSize': fileSize,
        'timestamp': timestamp,
        'seen': seen,
        'isDeleted': isDeleted,
        'deletedFor': deletedFor,
      };

  factory MessageModel.fromMap(Map<String, dynamic> map) => MessageModel(
        id: map['id'] ?? '',
        senderId: map['senderId'] ?? '',
        text: map['text'] ?? '',
        type: MessageType.values.firstWhere(
          (e) => e.name == (map['type'] ?? 'text'),
          orElse: () => MessageType.text,
        ),
        mediaUrl: map['mediaUrl'] ?? '',
        fileName: map['fileName'] ?? '',
        fileSize: map['fileSize'] ?? 0,
        timestamp: map['timestamp'] ?? 0,
        seen: map['seen'] ?? false,
        isDeleted: map['isDeleted'] ?? false,
        deletedFor: List<String>.from(map['deletedFor'] ?? []),
      );
}
