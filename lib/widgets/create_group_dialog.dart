import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../providers/group_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/auto_wallet_theme.dart';

class CreateGroupDialog extends StatefulWidget {
  const CreateGroupDialog({super.key});

  @override
  State<CreateGroupDialog> createState() => _CreateGroupDialogState();
}

class _CreateGroupDialogState extends State<CreateGroupDialog> {
  final _formKey = GlobalKey<FormState>();
  final _groupNameController = TextEditingController();
  final _groupDescriptionController = TextEditingController();

  @override
  void dispose() {
    _groupNameController.dispose();
    _groupDescriptionController.dispose();
    super.dispose();
  }

  Future<void> _createGroup() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final groupProvider = Provider.of<GroupProvider>(context, listen: false);

      if (authProvider.currentUser == null) return;

      final success = await groupProvider.createGroup(
        _groupNameController.text.trim(),
        authProvider.currentUser!.userId,
      );

      if (mounted) {
        if (success) {
          Fluttertoast.showToast(
            msg: 'Group created successfully!',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
          Navigator.of(context).pop();
        } else {
          Fluttertoast.showToast(
            msg: 'Failed to create group. Please try again.',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.red,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      title: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: AutoWalletTheme.actionGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.group_add_rounded,
              color: AutoWalletTheme.ink,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Text('Create group')),
        ],
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              label: 'groupNameField',
              textField: true,
              child: TextFormField(
                key: const ValueKey('groupNameField'),
                controller: _groupNameController,
                decoration: const InputDecoration(
                  labelText: 'Group Name',
                  hintText: 'Class friends, hostel room, food table',
                  prefixIcon: Icon(Icons.wallet_rounded),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a group name';
                  }
                  return null;
                },
                autofocus: true,
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              label: 'groupDescriptionField',
              textField: true,
              child: TextFormField(
                key: const ValueKey('groupDescriptionField'),
                controller: _groupDescriptionController,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Short note about this group',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
      actions: [
        Semantics(
          label: 'cancelGroupButton',
          button: true,
          child: TextButton(
            key: const ValueKey('cancelGroupButton'),
            onPressed: groupProvider.isLoading
                ? null
                : () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ),
        Semantics(
          label: 'createGroupConfirmButton',
          button: true,
          child: ElevatedButton(
            key: const ValueKey('createGroupConfirmButton'),
            onPressed: groupProvider.isLoading ? null : _createGroup,
            child: groupProvider.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Create'),
          ),
        ),
      ],
    );
  }
}
