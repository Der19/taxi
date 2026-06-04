// message.dart
class Message {
  final int id;
  final int chatId;
  final int senderId;
  final int recipientId;
  final String recipientUsername;
  final String message;
  String status;
  final DateTime timestamp;

  // final String? fileUrl;
  // final String? fileType; // "image", "pdf", "audio"

  Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.recipientId,
    required this.recipientUsername,
    required this.message,
    this.status = 'sending',
    required this.timestamp,

    // this.fileUrl,
    // this.fileType,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      chatId: json['chat'],
      senderId: json['sender'],
      recipientId: json['recipient'],
      recipientUsername: json['recipient_username'] ?? '',
      message: json['message'] ?? '',
      status: json['status'] ?? 'sent',
      timestamp: DateTime.parse(json['timestamp']),

      // fileUrl: json['file_url'],
      // fileType: json['file_type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chat': chatId,
      'sender': senderId,
      'recipient': recipientId,
      'recipient_username': recipientUsername,
      'message': message,
      'status': status,
      'timestamp': timestamp.toIso8601String(),

      // 'fileUrl': fileUrl,
      // 'fileType': fileType
    };
  }
}
