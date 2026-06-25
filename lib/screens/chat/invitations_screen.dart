import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/chat_provider.dart';
import '../../theme/auto_wallet_theme.dart';
import '../../widgets/auto_wallet_brand.dart';

class InvitationsScreen extends StatelessWidget {
  const InvitationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    final invitations = chatProvider.pendingInvitations;

    return Scaffold(
      appBar: AppBar(
        title: const AutoWalletAppBarTitle(subtitle: 'group invites'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AutoWalletTheme.primaryGradient,
          ),
        ),
      ),
      body: invitations.isEmpty
          ? const AutoWalletEmptyState(
              icon: Icons.mail_outline_rounded,
              title: 'No pending invitations',
              message:
                  'Group invitations will appear here when classmates add you.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: invitations.length,
              itemBuilder: (context, index) {
                final invitation = invitations[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AnimatedEntrance(
                    delayMs: 60 * index,
                    child: AutoWalletPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  gradient: AutoWalletTheme.warmGradient,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  invitation.groupName.isNotEmpty
                                      ? invitation.groupName[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    color: AutoWalletTheme.ink,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      invitation.groupName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Invited by ${invitation.inviterName}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      chatProvider.rejectInvitation(invitation),
                                  icon: const Icon(Icons.close_rounded),
                                  label: const Text('Decline'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AutoWalletTheme.coral,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () =>
                                      chatProvider.acceptInvitation(invitation),
                                  icon: const Icon(Icons.check_rounded),
                                  label: const Text('Accept'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
