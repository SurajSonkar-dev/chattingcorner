class GroupModel {
  final String id;
  final String name;
  final String photoUrl;
  final List<String> members;
  final String lastMessage;
  final int lastMessageTime;
  final String createdBy;

  GroupModel({
    required this.id,
    required this.name,
    this.photoUrl = '',
    required this.members,
    this.lastMessage = '',
    this.lastMessageTime = 0,
    required this.createdBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'photoUrl': photoUrl,
      'members': members,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime,
      'createdBy': createdBy,
    };
  }

  factory GroupModel.fromMap(Map<String, dynamic> map) {
    return GroupModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      members: List<String>.from(map['members'] ?? []),
      lastMessage: map['lastMessage'] ?? '',
      lastMessageTime: map['lastMessageTime'] ?? 0,
      createdBy: map['createdBy'] ?? '',
    );
  }
}
