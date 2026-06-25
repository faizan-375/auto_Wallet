import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/group_provider.dart';
import '../../../theme/auto_wallet_theme.dart';
import '../../../widgets/add_member_dialog.dart';
import '../../../widgets/auto_wallet_brand.dart';

class MembersTab extends StatelessWidget {
  const MembersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final group = groupProvider.currentGroup;
    final members = groupProvider.members;

    if (group == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final isAdmin = group.isAdmin(authProvider.currentUser?.userId ?? '');

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: AnimatedEntrance(
            child: AutoWalletPanel(
              gradient: AutoWalletTheme.primaryGradient,
              border: Border.all(color: Colors.white12),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: AutoWalletTheme.actionGradient,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.groups_rounded,
                      color: AutoWalletTheme.ink,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${members.length} students',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          isAdmin
                              ? 'Invite classmates and manage the group.'
                              : 'Everyone in this group shares the bill history.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.74),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isAdmin)
                    IconButton.filled(
                      tooltip: 'Invite member',
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => const AddMemberDialog(),
                        );
                      },
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                    ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: members.isEmpty
              ? const AutoWalletEmptyState(
                  icon: Icons.people_outline_rounded,
                  title: 'No members yet',
                  message: 'Invite students to start tracking shared bills.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: members.length,
                  itemBuilder: (context, index) {
                    final member = members[index];
                    final isGroupAdmin = group.createdBy == member.userId;
                    final isCurrentUser =
                        member.userId == authProvider.currentUser?.userId;
                    final canRemove =
                        isAdmin &&
                        !isGroupAdmin &&
                        !isCurrentUser &&
                        members.length > 1;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AnimatedEntrance(
                        delayMs: 45 * index,
                        child: AutoWalletPanel(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  gradient: isGroupAdmin
                                      ? AutoWalletTheme.warmGradient
                                      : AutoWalletTheme.actionGradient,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  member.name.isNotEmpty
                                      ? member.name[0].toUpperCase()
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
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            member.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleMedium,
                                          ),
                                        ),
                                        if (isGroupAdmin) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AutoWalletTheme.amber,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Text(
                                              'Admin',
                                              style: TextStyle(
                                                color: AutoWalletTheme.ink,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      member.email,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (canRemove)
                                IconButton.filledTonal(
                                  tooltip: 'Remove member',
                                  icon: const Icon(
                                    Icons.remove_circle_rounded,
                                    color: AutoWalletTheme.coral,
                                  ),
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        title: const Text('Remove member'),
                                        content: Text(
                                          'Are you sure you want to remove ${member.name} from this group?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text('Cancel'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,
                                              foregroundColor: Colors.white,
                                            ),
                                            child: const Text('Remove'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm == true) {
                                      final success = await groupProvider
                                          .removeMember(member.userId);
                                      if (context.mounted) {
                                        Fluttertoast.showToast(
                                          msg: success
                                              ? 'Member removed'
                                              : 'Failed to remove member',
                                          toastLength: Toast.LENGTH_SHORT,
                                          backgroundColor: success
                                              ? null
                                              : Colors.red,
                                        );
                                      }
                                    }
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
