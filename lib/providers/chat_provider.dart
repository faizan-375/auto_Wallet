import 'package:flutter/foundation.dart';
import '../models/message_model.dart';
import '../models/invitation_model.dart';
import '../services/firestore_service.dart';

class ChatProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<InvitationModel> _pendingInvitations = [];

  List<InvitationModel> get pendingInvitations => _pendingInvitations;

  void loadInvitations(String userId) {
    _firestoreService.getInvitationsStream(userId).listen((snapshot) {
      _pendingInvitations = snapshot.docs
          .map((doc) => InvitationModel.fromFirestore(doc))
          .toList();
      notifyListeners();
    });
  }

  Future<void> sendInvitation({
    required String groupId,
    required String groupName,
    required String inviterId,
    required String inviterName,
    required String inviteeId,
  }) async {
    final invitation = InvitationModel(
      invitationId: '',
      groupId: groupId,
      groupName: groupName,
      inviterId: inviterId,
      inviterName: inviterName,
      inviteeId: inviteeId,
      timestamp: DateTime.now(),
      status: InvitationStatus.pending,
    );
    await _firestoreService.sendInvitation(invitation.toMap());
  }

  Future<void> acceptInvitation(InvitationModel invitation) async {
    await _firestoreService.updateInvitationStatus(
      invitation.invitationId,
      InvitationStatus.accepted.toString(),
    );
    await _firestoreService.addMemberToGroup(
      invitation.groupId,
      invitation.inviteeId,
    );
  }

  Future<void> rejectInvitation(InvitationModel invitation) async {
    await _firestoreService.updateInvitationStatus(
      invitation.invitationId,
      InvitationStatus.rejected.toString(),
    );
  }

  Stream<List<MessageModel>> getMessages(String groupId) {
    return _firestoreService.getMessagesStream(groupId).map((snapshot) {
      return snapshot.docs
          .map((doc) => MessageModel.fromFirestore(doc))
          .toList();
    });
  }

  Future<void> sendMessage(String groupId, MessageModel message) async {
    await _firestoreService.sendMessage(groupId, message.toMap());
  }
}
