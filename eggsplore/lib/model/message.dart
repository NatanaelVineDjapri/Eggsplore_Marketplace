class Message {
  final int id;
  final int senderId;
  final int receiverId;
  final String message;
  final DateTime createdAt;
  final DateTime updatedAt;

  Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? 0,
      senderId: json['sender_id'] ?? 0,
      receiverId: json['receiver_id'] ?? 0,
      message: json['message'] ?? "", // default "" biar ga null
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(), // fallback biar ga crash
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }
}

class UserChat {
  final int id;
  final String name;
  final String email;
  final String? image; 

  UserChat({
    required this.id,
    required this.name,
    required this.email,
    this.image, 
  });

  factory UserChat.fromJson(Map<String, dynamic> json) {
    return UserChat(
      id: json['id'] ?? 0,
      name: json['name'] ?? "Unknown", 
      email: json['email'] ?? "-", 
      image: json['image'] as String?, 
    );
  }
}



/// Kontak di daftar chat beserta pesan terakhirnya.
class ChatContact {
  final int id;
  final String name;
  final String email;
  final String? image;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final bool lastMessageMine;

  ChatContact({
    required this.id,
    required this.name,
    required this.email,
    this.image,
    this.lastMessage,
    this.lastMessageAt,
    this.lastMessageMine = false,
  });

  factory ChatContact.fromJson(Map<String, dynamic> json) {
    return ChatContact(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      email: json['email'] ?? '-',
      image: json['image'] as String?,
      lastMessage: json['last_message'] as String?,
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.tryParse(json['last_message_at'].toString())
          : null,
      lastMessageMine: json['last_message_mine'] == true,
    );
  }
}
