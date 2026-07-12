class StatusModel {
  final String id;
  final String uid;
  final String userName;
  final String profilePic;
  final String mediaUrl;
  final String type;
  final List<String> viewers;
  final int timestamp;

  StatusModel({
    required this.id,
    required this.uid,
    required this.userName,
    this.profilePic = '',
    required this.mediaUrl,
    this.type = 'image',
    this.viewers = const [],
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'uid': uid,
      'userName': userName,
      'profilePic': profilePic,
      'mediaUrl': mediaUrl,
      'type': type,
      'viewers': viewers,
      'timestamp': timestamp,
    };
  }

  factory StatusModel.fromMap(Map<String, dynamic> map) {
    return StatusModel(
      id: map['id'] ?? '',
      uid: map['uid'] ?? '',
      userName: map['userName'] ?? '',
      profilePic: map['profilePic'] ?? '',
      mediaUrl: map['mediaUrl'] ?? '',
      type: map['type'] ?? 'image',
      viewers: List<String>.from(map['viewers'] ?? []),
      timestamp: map['timestamp'] ?? 0,
    );
  }
}
