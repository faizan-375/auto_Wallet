import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/auto_wallet_theme.dart';
import 'tabs/expenses_tab.dart';
import 'tabs/add_expense_tab.dart';
import 'tabs/members_tab.dart';
import 'tabs/summary_tab.dart';
import 'tabs/chat_tab.dart';

class GroupDetailScreen extends StatefulWidget {
  final String groupId;

  const GroupDetailScreen({super.key, required this.groupId});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late GroupProvider _groupProvider;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GroupProvider>(
        context,
        listen: false,
      ).loadGroup(widget.groupId);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _groupProvider = Provider.of<GroupProvider>(context, listen: false);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _groupProvider.clearCurrentGroup();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final group = groupProvider.currentGroup;

    if (group == null && !groupProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Group')),
        body: const Center(child: Text('Group not found')),
      );
    }

    final isAdmin =
        group != null &&
        authProvider.currentUser != null &&
        group.isAdmin(authProvider.currentUser!.userId);

    return Semantics(
      label: 'groupDetailScreen',
      container: true,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AutoWalletTheme.ink,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: AutoWalletTheme.primaryGradient,
            ),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                group?.groupName ?? 'Loading...',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                group == null
                    ? AutoWalletTheme.appTitle
                    : '${group.members.length} members splitting together',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          actions: group != null
              ? [
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert_rounded),
                    itemBuilder: (context) => [
                      if (isAdmin) ...[
                        const PopupMenuItem(
                          value: 'rename',
                          child: Row(
                            children: [
                              Icon(Icons.edit),
                              SizedBox(width: 8),
                              Text('Rename Group'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, color: Colors.red),
                              SizedBox(width: 8),
                              Text(
                                'Delete Group',
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const PopupMenuItem(
                        value: 'leave',
                        child: Row(
                          children: [
                            Icon(Icons.exit_to_app),
                            SizedBox(width: 8),
                            Text('Leave Group'),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'rename') {
                        _showRenameDialog(context, group);
                      } else if (value == 'delete') {
                        _showDeleteDialog(context);
                      } else if (value == 'leave') {
                        _showLeaveDialog(context);
                      }
                    },
                  ),
                ]
              : null,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(96),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                tabs: [
                  Semantics(
                    label: 'expensesTab',
                    button: true,
                    child: const Tab(
                      icon: Icon(Icons.receipt_long_rounded),
                      text: 'Expenses',
                    ),
                  ),
                  Semantics(
                    label: 'addExpenseTab',
                    button: true,
                    child: const Tab(
                      icon: Icon(Icons.add_card_rounded),
                      text: 'Add',
                    ),
                  ),
                  Semantics(
                    label: 'membersTab',
                    button: true,
                    child: const Tab(
                      icon: Icon(Icons.group_rounded),
                      text: 'Members',
                    ),
                  ),
                  Semantics(
                    label: 'summaryTab',
                    button: true,
                    child: const Tab(
                      icon: Icon(Icons.account_balance_wallet_rounded),
                      text: 'Summary',
                    ),
                  ),
                  Semantics(
                    label: 'chatTab',
                    button: true,
                    child: const Tab(
                      icon: Icon(Icons.chat_bubble_rounded),
                      text: 'Chat',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: group == null
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                controller: _tabController,
                children: [
                  const ExpensesTab(),
                  const AddExpenseTab(),
                  const MembersTab(),
                  const SummaryTab(),
                  ChatTab(groupId: widget.groupId, groupName: group.groupName),
                ],
              ),
      ),
    );
  }

  void _showRenameDialog(BuildContext context, group) {
    final controller = TextEditingController(text: group.groupName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text('Rename Group'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Group Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final groupProvider = Provider.of<GroupProvider>(
                context,
                listen: false,
              );
              await groupProvider.updateGroupName(controller.text.trim());
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text('Delete Group'),
        content: const Text(
          'Are you sure you want to delete this group? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final groupProvider = Provider.of<GroupProvider>(
                context,
                listen: false,
              );
              await groupProvider.deleteGroup();
              if (context.mounted) {
                Navigator.pop(context);
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showLeaveDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text('Leave Group'),
        content: const Text(
          'Are you sure you want to leave this group? You will no longer see its expenses or chat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final groupProvider = Provider.of<GroupProvider>(
                context,
                listen: false,
              );
              final authProvider = Provider.of<AuthProvider>(
                context,
                listen: false,
              );
              final userId = authProvider.currentUser?.userId;
              if (userId == null) return;
              final success = await groupProvider.leaveGroup(userId);
              if (context.mounted) {
                Navigator.pop(context);
                if (success) {
                  Navigator.pop(context);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }
}
