class UserModel {
  final String uid;
  final String name;
  final String email;
  final String profilePic;
  final String fcmToken;
  final bool isOnline;
  final int lastSeen;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.profilePic = '',
    this.fcmToken = '',
    this.isOnline = false,
    this.lastSeen = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'profilePic': profilePic,
      'fcmToken': fcmToken,
      'isOnline': isOnline,
      'lastSeen': lastSeen,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      profilePic: map['profilePic'] ?? '',
      fcmToken: map['fcmToken'] ?? '',
      isOnline: map['isOnline'] ?? false,
      lastSeen: map['lastSeen'] ?? 0,
    );
  }
}
