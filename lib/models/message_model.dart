import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType { text, image, system }

class MessageModel {
  final String messageId;
  final String senderId;
  final String senderName;
  final String groupId;
  final String text;
  final DateTime timestamp;
  final MessageType type;

  MessageModel({
    required this.messageId,
    required this.senderId,
    required this.senderName,
    required this.groupId,
    required this.text,
    required this.timestamp,
    this.type = MessageType.text,
  });

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return MessageModel(
      messageId: doc.id,
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      groupId: data['groupId'] ?? '',
      text: data['text'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      type: MessageType.values.firstWhere(
        (e) => e.toString() == data['type'],
        orElse: () => MessageType.text,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'groupId': groupId,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'type': type.toString(),
    };
  }
}
