class ChatUser {
  final String id;
  final String name;
  final String email;
  final String role;
  final String department;
  final String? lastMessage;
  final String? lastMessageTime;
  final int? unreadCount;

  ChatUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount,
  });

  factory ChatUser.fromJson(Map<String, dynamic> json) {
    return ChatUser(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      department: json['department'] ?? '',
      lastMessage: json['lastMessage'],
      lastMessageTime: json['lastMessageTime'],
      unreadCount: json['unreadCount'],
    );
  }
}

class Message {
  final String id;
  final String senderId;
  final String senderName;
  final String receiverId;
  final String receiverName;
  final String message;
  final String timestamp;
  final bool read;

  Message({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.receiverName,
    required this.message,
    required this.timestamp,
    required this.read,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? '',
      senderId: json['senderId'] ?? '',
      senderName: json['senderName'] ?? '',
      receiverId: json['receiverId'] ?? '',
      receiverName: json['receiverName'] ?? '',
      message: json['message'] ?? '',
      timestamp: json['timestamp'] ?? '',
      read: json['read'] ?? false,
    );
  }

  DateTime get messageTime => DateTime.parse(timestamp);
}

class Conversation {
  final ChatUser user;
  final Message? lastMessage;
  final int unreadCount;

  Conversation({
    required this.user,
    this.lastMessage,
    required this.unreadCount,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      user: ChatUser.fromJson(json['user']),
      lastMessage: json['lastMessage'] != null 
          ? Message.fromJson(json['lastMessage']) 
          : null,
      unreadCount: json['unreadCount'] ?? 0,
    );
  }
}