import 'package:cloud_firestore/cloud_firestore.dart';

enum InvitationStatus { pending, accepted, rejected }

class InvitationModel {
  final String invitationId;
  final String groupId;
  final String groupName;
  final String inviterId;
  final String inviterName;
  final String inviteeId;
  final DateTime timestamp;
  final InvitationStatus status;

  InvitationModel({
    required this.invitationId,
    required this.groupId,
    required this.groupName,
    required this.inviterId,
    required this.inviterName,
    required this.inviteeId,
    required this.timestamp,
    this.status = InvitationStatus.pending,
  });

  factory InvitationModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return InvitationModel(
      invitationId: doc.id,
      groupId: data['groupId'] ?? '',
      groupName: data['groupName'] ?? '',
      inviterId: data['inviterId'] ?? '',
      inviterName: data['inviterName'] ?? '',
      inviteeId: data['inviteeId'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      status: InvitationStatus.values.firstWhere(
        (e) => e.toString() == data['status'],
        orElse: () => InvitationStatus.pending,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'groupId': groupId,
      'groupName': groupName,
      'inviterId': inviterId,
      'inviterName': inviterName,
      'inviteeId': inviteeId,
      'timestamp': Timestamp.fromDate(timestamp),
      'status': status.toString(),
    };
  }
}
