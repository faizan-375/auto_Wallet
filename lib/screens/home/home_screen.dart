import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/group_provider.dart';
import '../../theme/auto_wallet_theme.dart';
import '../../widgets/auto_wallet_brand.dart';
import '../../widgets/create_group_dialog.dart';
import '../chat/invitations_screen.dart';
import '../group/group_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final groupProvider = Provider.of<GroupProvider>(context, listen: false);
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      if (authProvider.currentUser != null) {
        groupProvider.loadUserGroups(authProvider.currentUser!.userId);
        chatProvider.loadInvitations(authProvider.currentUser!.userId);
      }
    });
  }

  void _showCreateGroupDialog() {
    showDialog(context: context, builder: (_) => const CreateGroupDialog());
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Semantics(
      label: 'homeScreen',
      container: true,
      child: Scaffold(
        appBar: AppBar(
          title: const AutoWalletAppBarTitle(subtitle: 'shared bills'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Semantics(
                label: 'profileButton',
                button: true,
                child: IconButton.filledTonal(
                  key: const ValueKey('profileButton'),
                  tooltip: 'Profile',
                  onPressed: () => Navigator.pushNamed(context, '/profile'),
                  icon: const Icon(Icons.person_outline_rounded),
                ),
              ),
            ),
          ],
        ),
        body: authProvider.currentUser == null
            ? const Center(child: CircularProgressIndicator())
            : Consumer2<GroupProvider, ChatProvider>(
                builder: (context, groupProvider, chatProvider, child) {
                  final groups = groupProvider.groups;
                  final totalMembers = groups.fold<int>(
                    0,
                    (sum, group) => sum + group.members.length,
                  );
                  final pendingInvites = chatProvider.pendingInvitations.length;

                  return CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                          child: AnimatedEntrance(
                            child: AutoWalletPanel(
                              gradient: AutoWalletTheme.primaryGradient,
                              border: Border.all(color: Colors.white12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const AutoWalletLogo(
                                        size: 54,
                                        showShadow: false,
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Hi, ${authProvider.currentUser!.name}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 24,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            Text(
                                              'Track paid bills and settle friends faster.',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: Colors.white.withValues(
                                                  alpha: 0.74,
                                                ),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      MetricChip(
                                        icon: Icons.groups_rounded,
                                        label: 'groups',
                                        value: '${groups.length}',
                                      ),
                                      MetricChip(
                                        icon: Icons.people_alt_rounded,
                                        label: 'members',
                                        value: '$totalMembers',
                                        color: AutoWalletTheme.mint,
                                      ),
                                      MetricChip(
                                        icon: Icons.mark_email_unread_rounded,
                                        label: 'invites',
                                        value: '$pendingInvites',
                                        color: AutoWalletTheme.amber,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                          child: Row(
                            children: [
                              const Expanded(
                                child: AutoWalletSectionLabel(
                                  'Your groups',
                                  icon: Icons.wallet_rounded,
                                ),
                              ),
                              if (pendingInvites > 0)
                                TextButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const InvitationsScreen(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.notifications_rounded),
                                  label: Text('$pendingInvites pending'),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (groups.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: AutoWalletEmptyState(
                            icon: Icons.group_add_rounded,
                            title: 'No groups yet',
                            message:
                                'Create a group for your class, hostel room, trip, or friends table.',
                            action: ElevatedButton.icon(
                              onPressed: _showCreateGroupDialog,
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Create group'),
                            ),
                          ),
                        )
                      else
                        Semantics(
                          label: 'groupList',
                          child: SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final group = groups[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: AnimatedEntrance(
                                    delayMs: 60 * index,
                                    child: PressableScale(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => GroupDetailScreen(
                                              groupId: group.groupId,
                                            ),
                                          ),
                                        );
                                      },
                                      child: AutoWalletPanel(
                                        padding: const EdgeInsets.all(14),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 58,
                                              height: 58,
                                              decoration: BoxDecoration(
                                                gradient: index.isEven
                                                    ? AutoWalletTheme
                                                          .actionGradient
                                                    : AutoWalletTheme
                                                          .warmGradient,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              alignment: Alignment.center,
                                              child: Text(
                                                group.groupName.isNotEmpty
                                                    ? group.groupName[0]
                                                          .toUpperCase()
                                                    : '?',
                                                style: const TextStyle(
                                                  color: AutoWalletTheme.ink,
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    group.groupName,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: Theme.of(
                                                      context,
                                                    ).textTheme.titleMedium,
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Wrap(
                                                    spacing: 8,
                                                    runSpacing: 6,
                                                    children: [
                                                      _InfoPill(
                                                        icon: Icons
                                                            .people_rounded,
                                                        label:
                                                            '${group.members.length} members',
                                                      ),
                                                      _InfoPill(
                                                        icon: Icons
                                                            .calendar_month_rounded,
                                                        label:
                                                            '${group.createdAt.day}/${group.createdAt.month}/${group.createdAt.year}',
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            const Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              size: 16,
                                              color: AutoWalletTheme.muted,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }, childCount: groups.length),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
        floatingActionButton: Semantics(
          label: 'createGroupButton',
          button: true,
          child: FloatingActionButton.extended(
            key: const ValueKey('createGroupButton'),
            onPressed: _showCreateGroupDialog,
            icon: const Icon(Icons.add_rounded),
            label: const Text('New group'),
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: AutoWalletTheme.cloud,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AutoWalletTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AutoWalletTheme.teal),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: AutoWalletTheme.muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
